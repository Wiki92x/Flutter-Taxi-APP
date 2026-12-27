import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/errors.dart';
import '../core/geo.dart';
import '../core/iraq.dart';
import '../core/lang.dart';
import '../data/models.dart';
import '../data/rides.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key, required this.me, required this.onSignOut});
  final Profile me;
  final Future<void> Function() onSignOut;

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  late final _rides = Rides(widget.me);
  final _map = MapController();
  bool _ready = false;

  bool _online = false;
  bool _resuming = false;
  LatLng? _at;
  double _heading = 0;
  DateTime _reported = DateTime(2000);

  StreamSubscription<List<Ride>>? _mineSub, _waitingSub;
  StreamSubscription<LatLng>? _gps;
  Timer? _tick;

  List<Ride>? _mine;
  List<Ride> _waiting = const [];
  final _declined = <String>{};
  Object? _error;

  /// The ride seen while active, kept on screen after it ends.
  String? _following;
  RoutePlan? _route;
  String? _routeKey;
  String? _riderPhone;
  String? _alerted;

  @override
  void initState() {
    super.initState();
    _mineSub = _rides.mine().listen(_onMine,
        onError: (Object e) => setState(() => _error = e));
    // Lets old requests drop off the screen by themselves.
    _tick = Timer.periodic(
        const Duration(seconds: 20), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _mineSub?.cancel();
    _waitingSub?.cancel();
    _gps?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  Ride? get _active {
    for (final r in _mine ?? const <Ride>[]) {
      if (r.isActive) return r;
    }
    return null;
  }

  Ride? get _shown {
    final a = _active;
    if (a != null) return a;
    for (final r in _mine ?? const <Ride>[]) {
      if (r.id == _following) return r;
    }
    return null;
  }

  void _onMine(List<Ride> rides) {
    final before = _active?.status;
    setState(() {
      _mine = rides;
      _error = null;
    });
    final a = _active;
    if (a == null) return;
    if (before != a.status) _fit();
    if (_following != a.id) {
      _following = a.id;
      _riderPhone = null;
      _rides.riderPhone(a.id).then((p) {
        if (mounted && _following == a.id) setState(() => _riderPhone = p);
      }).catchError((_) {});
    }
    _loadRoute(a);
    // The app was closed during a ride: start sharing the location again.
    if (!_online && !_resuming) {
      _resuming = true;
      _goOnline().catchError((Object e) {
        if (mounted) showError(context, e);
      }).whenComplete(() => _resuming = false);
    }
  }

  void _loadRoute(Ride a) {
    final toPickup = a.status == RideStatus.accepted;
    final key = '${a.id}$toPickup';
    if (_routeKey == key) return;
    final from = toPickup ? _at : a.pickup.point;
    if (from == null) return;
    _routeKey = key;
    planRoute(from, toPickup ? a.pickup.point : a.dropoff.point).then((p) {
      if (!mounted || _routeKey != key) return;
      setState(() => _route = p);
      _fit();
    });
  }

  Future<void> _goOnline() async {
    final here = await whereAmI();
    await _rides.goOnline(here);
    if (!mounted) return;
    setState(() {
      _online = true;
      _at = here;
    });
    if (_ready) _map.move(here, 15);
    _waitingSub?.cancel();
    _waitingSub = _rides.waiting().listen(_onWaiting,
        onError: (Object e) => setState(() => _error = e));
    _gps?.cancel();
    _gps = driverPositions(tr('notifTitle'), tr('notifText'))
        .listen(_onPosition, onError: (Object e) {
      if (mounted) showError(context, e);
    });
    final a = _active;
    if (a != null) _loadRoute(a);
  }

  Future<void> _goOffline() async {
    await _rides.goOffline();
    await _waitingSub?.cancel();
    await _gps?.cancel();
    if (!mounted) return;
    setState(() {
      _online = false;
      _waiting = const [];
    });
  }

  void _onPosition(LatLng p) {
    final old = _at;
    setState(() {
      if (old != null && kmBetween(old, p) > .004) {
        _heading = headingOf(old, p);
      }
      _at = p;
    });
    final now = DateTime.now();
    final a = _active;
    // Often during a ride, slower while waiting.
    final gap = Duration(seconds: a != null ? 4 : 25);
    if (now.difference(_reported) >= gap) {
      _reported = now;
      _rides.report(p, rideId: a?.id);
    }
    if (a != null) _loadRoute(a);
  }

  void _onWaiting(List<Ride> rides) {
    setState(() => _waiting = rides);
    final next = _offer;
    if (next != null && next.id != _alerted && _active == null) {
      _alerted = next.id;
      _buzz(next.id);
    }
  }

  Future<void> _buzz(String id) async {
    for (var i = 0; i < 6 && mounted && _offer?.id == id; i++) {
      await HapticFeedback.vibrate();
      await SystemSound.play(SystemSoundType.click);
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }
  }

  Iterable<Ride> get _open {
    final now = DateTime.now();
    return _waiting.where((r) =>
        !_declined.contains(r.id) &&
        (r.createdAt == null ||
            now.difference(r.createdAt!) < requestLifetime));
  }

  double _kmTo(Ride r) => _at == null ? 0 : kmBetween(_at!, r.pickup.point);

  /// The nearest request this driver can take.
  Ride? get _offer {
    final near = _open.where((r) => _kmTo(r) <= searchRadiusKm).toList()
      ..sort((a, b) => _kmTo(a).compareTo(_kmTo(b)));
    return near.isEmpty ? null : near.first;
  }

  Future<void> _accept(Ride r) async {
    try {
      await _rides.accept(r.id, _at ?? r.pickup.point);
    } on RideTaken {
      setState(() => _declined.add(r.id));
      rethrow;
    }
  }

  void _fit() {
    if (!_ready) return;
    final a = _active;
    if (a == null) {
      if (_at != null) _map.move(_at!, 15);
      return;
    }
    fitMap(_map, [
      if (_at != null) _at!,
      a.status == RideStatus.accepted || a.status == RideStatus.arrived
          ? a.pickup.point
          : a.dropoff.point,
    ]);
  }

  int get _today {
    final n = DateTime.now();
    return (_mine ?? const <Ride>[])
        .where((r) =>
            r.status == RideStatus.completed &&
            r.createdAt != null &&
            r.createdAt!.year == n.year &&
            r.createdAt!.month == n.month &&
            r.createdAt!.day == n.day)
        .fold(0, (sum, r) => sum + r.fare);
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
          body: Center(
              child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(errorText(_error!),
                      textAlign: TextAlign.center))));
    }
    if (_mine == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ride = _shown;
    final offer = ride == null && _online ? _offer : null;
    final onMap = ride ?? offer;
    return Scaffold(
      body: MapPage(
        menu: AccountMenu(
          trips: _rides.mine,
          onSignOut: _active != null
              ? null
              : () async {
                  if (_online) await _goOffline();
                  await widget.onSignOut();
                },
        ),
        leading: Material(
          color: ink,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(tr('todayEarned', {'fare': money(_today)}),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
        onLocate: _online ? _fit : null,
        map: TaxiMap(
          controller: _map,
          center: _at ?? baghdad,
          onReady: () => _ready = true,
          layers: [
            if (_route != null && _active != null) routeLayer(_route!.points),
            MarkerLayer(markers: [
              if (onMap != null) ...[
                pickupMarker(onMap.pickup.point),
                dropoffMarker(onMap.dropoff.point),
              ],
              if (_at != null) carMarker(_at!, heading: _heading),
            ]),
          ],
        ),
        panel: Panel(
            children: ride != null
                ? _ridePanel(ride)
                : offer != null
                    ? _offerPanel(offer)
                    : _idlePanel()),
      ),
    );
  }

  List<Widget> _idlePanel() {
    if (!_online) {
      return [
        Heading(tr('offline'), hint: tr('offlineHint')),
        const SizedBox(height: 16),
        ActionButton(tr('goOnline'), _goOnline,
            key: const Key('goOnline'), color: go),
      ];
    }
    final far = _open.length;
    return [
      Heading(tr('online'),
          hint: far == 0
              ? tr('waiting')
              : tr('farAway', {'n': far, 'km': searchRadiusKm.toInt()})),
      const SizedBox(height: 16),
      ActionButton(tr('goOffline'), _goOffline,
          key: const Key('goOffline'), outlined: true),
    ];
  }

  List<Widget> _offerPanel(Ride r) => [
        Heading(tr('newRide'),
            hint: '${tr(r.vehicle)}, ${tr('tripSize', {
                  'km': r.km.toStringAsFixed(1),
                  'min': r.minutes.ceil()
                })}'),
        const SizedBox(height: 8),
        Text(money(r.fare), style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        TripLines(placeName(r.pickup), placeName(r.dropoff)),
        const SizedBox(height: 10),
        Text(tr('toPickup', {'km': _kmTo(r).toStringAsFixed(1)}),
            style: const TextStyle(color: muted)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: ActionButton(tr('decline'),
                () async => setState(() => _declined.add(r.id)),
                key: const Key('decline'), outlined: true),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: ActionButton(tr('accept'), () => _accept(r),
                key: const Key('accept'), color: go),
          ),
        ]),
      ];

  List<Widget> _ridePanel(Ride r) {
    Widget step(String label, RideStatus next) =>
        ActionButton(tr(label), () => _rides.moveTo(r.id, next),
            key: Key(next.name), color: go);
    Widget nav(LatLng to) => OutlinedButton.icon(
        onPressed: () => navigateTo(to),
        icon: const Icon(Icons.navigation_outlined),
        label: Text(tr('navigate')));
    final cancel = ActionButton(
        tr('cancelRide'), () => _rides.moveTo(r.id, RideStatus.cancelled),
        key: const Key('cancel'), outlined: true, color: stop);
    final contact = [
      if (_riderPhone != null) ...[
        const SizedBox(height: 10),
        ContactButtons(_riderPhone!),
      ],
    ];
    const gap = SizedBox(height: 14);

    switch (r.status) {
      case RideStatus.requested: // never the driver's own ride
        return const [];
      case RideStatus.accepted:
        return [
          Heading(tr('goToPickup', {'name': r.riderName}),
              hint: placeName(r.pickup)),
          gap,
          nav(r.pickup.point),
          ...contact,
          gap,
          step('iArrived', RideStatus.arrived),
          const SizedBox(height: 10),
          cancel,
        ];
      case RideStatus.arrived:
        return [
          Heading(tr('waitRider', {'name': r.riderName}),
              hint: placeName(r.pickup)),
          ...contact,
          gap,
          step('startTrip', RideStatus.started),
          const SizedBox(height: 10),
          cancel,
        ];
      case RideStatus.started:
        return [
          Heading(tr('driveTo'), hint: placeName(r.dropoff)),
          gap,
          nav(r.dropoff.point),
          gap,
          step('complete', RideStatus.completed),
        ];
      case RideStatus.completed:
        return [
          Heading(tr('tripDone')),
          const SizedBox(height: 10),
          Text(tr('collect', {'fare': money(r.fare)}),
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 18),
          _doneButton(),
        ];
      case RideStatus.cancelled:
        return [
          Heading(tr(r.cancelledBy == 'rider' ? 'riderCancelled' : 'cancelled')),
          const SizedBox(height: 16),
          _doneButton(),
        ];
    }
  }

  Widget _doneButton() => ActionButton(tr('done'), () async {
        setState(() {
          _following = null;
          _route = null;
          _routeKey = null;
        });
      }, key: const Key('done'));
}
