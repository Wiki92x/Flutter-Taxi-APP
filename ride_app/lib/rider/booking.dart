import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/errors.dart';
import '../core/geo.dart';
import '../core/iraq.dart';
import '../core/lang.dart';
import '../data/rides.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

enum _Step { pickup, dropoff, confirm }

/// Pickup pin, destination pin, then car and price.
class Booking extends StatefulWidget {
  const Booking({super.key, required this.rides, required this.menu});
  final Rides rides;
  final Widget menu;

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  final _map = MapController();
  _Step _step = _Step.pickup;
  LatLng _center = baghdad;
  String? _address;
  bool _resolving = false;
  bool _ready = false;
  Timer? _debounce;
  int _lookup = 0;

  Place? _pickup;
  Place? _dropoff;
  RoutePlan? _route;
  Vehicle _vehicle = Vehicle.all.first;
  Stream<List<LatLng>>? _cars;

  @override
  void initState() {
    super.initState();
    _cars = widget.rides.driversNear(_center);
    _locate(quiet: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _locate({bool quiet = false}) async {
    try {
      final here = await whereAmI();
      if (!mounted || _step == _Step.confirm) return;
      _cars = widget.rides.driversNear(here);
      _jump(here);
    } catch (e) {
      if (!mounted) return;
      _moved(_center, now: true);
      showError(context, e);
    }
  }

  void _jump(LatLng p, {String? address}) {
    if (_ready) {
      _map.move(p, 16);
    }
    _moved(p, address: address, now: true);
  }

  void _moved(LatLng p, {String? address, bool now = false}) {
    if (_step == _Step.confirm) return;
    if (!now && p == _center) return;
    _center = p;
    _debounce?.cancel();
    final id = ++_lookup;
    setState(() {
      _address = address;
      _resolving = address == null;
    });
    if (address != null) return;
    _debounce = Timer(Duration(milliseconds: now ? 0 : 700), () async {
      final found = await addressOf(p);
      if (!mounted || id != _lookup) return;
      setState(() {
        _address = found;
        _resolving = false;
      });
    });
  }

  Place get _here => Place(_center, _address ?? '');

  void _setPickup() {
    setState(() {
      _pickup = _here;
      _step = _Step.dropoff;
    });
  }

  Future<void> _setDropoff() async {
    if (kmBetween(_pickup!.point, _center) < .15) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr('tooClose'))));
      return;
    }
    final to = _here;
    final route = await planRoute(_pickup!.point, to.point);
    if (!mounted) return;
    setState(() {
      _dropoff = to;
      _route = route;
      _step = _Step.confirm;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) fitMap(_map, route.points);
    });
  }

  void _back() {
    final at = _step == _Step.confirm ? _dropoff! : _pickup!;
    setState(() {
      _step = _step == _Step.confirm ? _Step.dropoff : _Step.pickup;
      _route = null;
    });
    _jump(at.point, address: at.address.isEmpty ? null : at.address);
  }

  Future<void> _search() async {
    final p = await Navigator.of(context).push<Place>(
        MaterialPageRoute(builder: (_) => PlaceSearch(near: _center)));
    if (p != null && mounted) _jump(p.point, address: p.address);
  }

  Future<void> _request() async {
    await widget.rides.request(
        pickup: _pickup!, dropoff: _dropoff!, vehicle: _vehicle, route: _route!);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _step == _Step.pickup,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _back();
        },
        child: MapPage(
          menu: widget.menu,
          leading: _step == _Step.pickup
              ? null
              : RoundButton(Icons.arrow_back, _back, key: const Key('back')),
          onLocate: _step == _Step.confirm ? null : _locate,
          map: StreamBuilder<List<LatLng>>(
            stream: _cars,
            builder: (context, cars) => TaxiMap(
              controller: _map,
              center: _center,
              onReady: () {
                _ready = true;
                _map.move(_center, 15);
              },
              onMoved: (p) => _moved(p),
              layers: [
                if (_route != null) routeLayer(_route!.points),
                MarkerLayer(markers: [
                  if (_step != _Step.confirm)
                    for (final c in cars.data ?? const <LatLng>[]) carMarker(c),
                  if (_step != _Step.pickup) pickupMarker(_pickup!.point),
                  if (_step == _Step.confirm) dropoffMarker(_dropoff!.point),
                ]),
              ],
            ),
          ),
          overMap: _step == _Step.confirm
              ? null
              : IgnorePointer(child: _CenterPin(_step == _Step.pickup ? go : taxi)),
          panel: _step == _Step.confirm ? _confirmPanel() : _pinPanel(),
        ),
      );

  Widget _pinPanel() {
    final pickup = _step == _Step.pickup;
    return Panel(children: [
      Heading(tr(pickup ? 'whereFrom' : 'whereTo'), hint: tr('moveMap')),
      const SizedBox(height: 14),
      Material(
        color: wash,
        borderRadius: BorderRadius.circular(10),
        child: ListTile(
          key: const Key('address'),
          onTap: _search,
          leading: const Icon(Icons.search, color: ink),
          title: Text(
            _resolving ? tr('finding') : (_address ?? tr('pinned')),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      const SizedBox(height: 14),
      ActionButton(tr(pickup ? 'setPickup' : 'setDropoff'),
          pickup ? () async => _setPickup() : _setDropoff,
          key: Key(pickup ? 'setPickup' : 'setDropoff')),
    ]);
  }

  Widget _confirmPanel() {
    final r = _route!;
    return Panel(children: [
      TripLines(placeName(_pickup!), placeName(_dropoff!)),
      const SizedBox(height: 10),
      Text(
          tr('tripSize',
              {'km': r.km.toStringAsFixed(1), 'min': r.minutes.ceil()}),
          style: const TextStyle(color: muted)),
      const SizedBox(height: 10),
      for (final v in Vehicle.all) _vehicleRow(v, r),
      const SizedBox(height: 10),
      Text(tr('cash'), style: const TextStyle(color: muted)),
      const SizedBox(height: 10),
      ActionButton(tr('request', {'car': tr(_vehicle.id)}), _request,
          key: const Key('request')),
    ]);
  }

  Widget _vehicleRow(Vehicle v, RoutePlan r) {
    final on = v == _vehicle;
    return Semantics(
      selected: on,
      button: true,
      child: InkWell(
        key: Key('car_${v.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _vehicle = v),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: on ? wash : null,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: on ? ink : Colors.transparent, width: 2),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr(v.id),
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(tr('seats', {'n': v.seats}),
                      style: const TextStyle(color: muted, fontSize: 14)),
                ],
              ),
            ),
            Text(money(fareIqd(v, r.km, r.minutes)),
                style: Theme.of(context).textTheme.titleMedium),
          ]),
        ),
      ),
    );
  }
}

/// Its tip marks the middle of the map.
class _CenterPin extends StatelessWidget {
  const _CenterPin(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
        child: SizedBox(
          height: 96,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: 48,
              child: Column(children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: ink, width: 6),
                  ),
                ),
                Container(width: 4, height: 20, color: ink),
              ]),
            ),
          ),
        ),
      );
}

class PlaceSearch extends StatefulWidget {
  const PlaceSearch({super.key, required this.near});
  final LatLng near;

  @override
  State<PlaceSearch> createState() => _PlaceSearchState();
}

class _PlaceSearchState extends State<PlaceSearch> {
  Timer? _debounce;
  int _run = 0;
  List<Place>? _found;
  Object? _error;
  bool _busy = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changed(String q) {
    _debounce?.cancel();
    final id = ++_run;
    if (q.trim().length < 2) {
      setState(() {
        _found = null;
        _busy = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      setState(() => _busy = true);
      List<Place>? found;
      Object? error;
      try {
        found = await searchPlaces(q.trim(), widget.near);
      } catch (_) {
        error = TimeoutException('search');
      }
      if (!mounted || id != _run) return;
      setState(() {
        _found = found;
        _error = error;
        _busy = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: TextField(
            autofocus: true,
            onChanged: _changed,
            decoration: InputDecoration(
                hintText: tr('search'), isDense: true),
          ),
          bottom: _busy
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(minHeight: 3))
              : null,
        ),
        body: _error != null
            ? _message(errorText(_error!))
            : (_found?.isEmpty ?? false)
                ? _message(tr('noPlaces'))
                : ListView(children: [
                    for (final p in _found ?? const <Place>[])
                      ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: Text(p.address),
                        subtitle: Text(
                            '${kmBetween(widget.near, p.point).toStringAsFixed(1)} km'),
                        onTap: () => Navigator.of(context).pop(p),
                      ),
                  ]),
      );

  Widget _message(String s) =>
      Padding(padding: const EdgeInsets.all(24), child: Text(s));
}
