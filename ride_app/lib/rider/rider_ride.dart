import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/geo.dart';
import '../core/iraq.dart';
import '../core/lang.dart';
import '../data/models.dart';
import '../data/rides.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'rider_home.dart';

const _giveUpAfter = Duration(minutes: 3);

class RiderRide extends StatefulWidget {
  const RiderRide({
    super.key,
    required this.ride,
    required this.rides,
    required this.menu,
    required this.onDone,
  });
  final Ride ride;
  final Rides rides;
  final Widget menu;
  final VoidCallback onDone;

  @override
  State<RiderRide> createState() => _RiderRideState();
}

class _RiderRideState extends State<RiderRide> {
  final _map = MapController();
  bool _ready = false;
  RoutePlan? _route;
  Timer? _giveUp;
  bool _iCancelled = false;
  bool _gaveUp = false;
  double _heading = 0;
  int _stars = 0;

  Ride get r => widget.ride;

  @override
  void initState() {
    super.initState();
    planRoute(r.pickup.point, r.dropoff.point).then((p) {
      if (mounted) setState(() => _route = p);
    });
    if (r.status == RideStatus.requested) {
      final age = r.createdAt == null
          ? Duration.zero
          : DateTime.now().difference(r.createdAt!);
      var left = _giveUpAfter - age;
      if (left.isNegative) left = Duration.zero;
      if (left > _giveUpAfter) left = _giveUpAfter;
      _giveUp = Timer(left, () async {
        if (r.status != RideStatus.requested) return;
        _gaveUp = true;
        try {
          await widget.rides.moveTo(r.id, RideStatus.cancelled);
        } catch (_) {
          _gaveUp = false; // accepted at the last second, or no internet
        }
      });
    }
  }

  @override
  void didUpdateWidget(RiderRide old) {
    super.didUpdateWidget(old);
    final a = old.ride.driverAt, b = r.driverAt;
    if (a != null && b != null && kmBetween(a, b) > .004) {
      _heading = headingOf(a, b);
    }
    if (old.ride.status != r.status) {
      _giveUp?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
    }
  }

  @override
  void dispose() {
    _giveUp?.cancel();
    super.dispose();
  }

  void _fit() {
    if (!_ready || !mounted) return;
    final coming =
        r.status == RideStatus.accepted || r.status == RideStatus.arrived;
    fitMap(_map, [
      if (r.driverAt != null && r.isActive) r.driverAt!,
      if (r.status != RideStatus.started) r.pickup.point,
      if (!coming) r.dropoff.point,
    ]);
  }

  Future<void> _cancel() async {
    _iCancelled = true;
    try {
      await widget.rides.moveTo(r.id, RideStatus.cancelled);
      widget.onDone();
    } catch (_) {
      _iCancelled = false;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => MapPage(
        menu: widget.menu,
        onLocate: _fit,
        map: TaxiMap(
          controller: _map,
          center: r.pickup.point,
          onReady: () {
            _ready = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => _fit());
          },
          layers: [
            if (_route != null) routeLayer(_route!.points),
            MarkerLayer(markers: [
              pickupMarker(r.pickup.point),
              dropoffMarker(r.dropoff.point),
              if (r.driverAt != null && r.isActive)
                carMarker(r.driverAt!, heading: _heading),
            ]),
          ],
        ),
        panel: Panel(children: _panel()),
      );

  List<Widget> _panel() {
    final name = r.driverName ?? '';
    final cancel = ActionButton(tr('cancelRide'), _cancel,
        key: const Key('cancel'), outlined: true, color: stop);
    switch (r.status) {
      case RideStatus.requested:
        return [
          Heading(tr('searching'), hint: tr('searchingHint')),
          const SizedBox(height: 16),
          const LinearProgressIndicator(color: taxi, backgroundColor: line),
          const SizedBox(height: 16),
          TripLines(placeName(r.pickup), placeName(r.dropoff)),
          _fareRow(),
          cancel,
        ];
      case RideStatus.accepted:
        final km = r.driverAt == null
            ? null
            : kmBetween(r.driverAt!, r.pickup.point);
        return [
          Heading(tr('driverComing', {'name': name}),
              hint: km == null
                  ? null
                  : tr('driverEta', {'min': cityMinutes(km)})),
          ..._driver(),
          const SizedBox(height: 10),
          cancel,
        ];
      case RideStatus.arrived:
        return [
          Heading(tr('driverHere', {'name': name}), hint: tr('driverHereHint')),
          ..._driver(),
          const SizedBox(height: 10),
          cancel,
        ];
      case RideStatus.started:
        final LatLng? at = r.driverAt;
        return [
          Heading(tr('onTrip'),
              hint: at == null
                  ? null
                  : tr('driverEta', {
                      'min': cityMinutes(kmBetween(at, r.dropoff.point))
                    })),
          const SizedBox(height: 14),
          TripLines(placeName(r.pickup), placeName(r.dropoff)),
          _fareRow(),
        ];
      case RideStatus.completed:
        return [
          Heading(tr('arrivedDone')),
          const SizedBox(height: 10),
          Text(tr('payCash', {'fare': money(r.fare)}),
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 18),
          Text(tr('rateDriver', {'name': name})),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                key: Key('star$i'),
                tooltip: '$i',
                onPressed: () => setState(() => _stars = i),
                iconSize: 34,
                icon: Icon(i <= _stars ? Icons.star : Icons.star_border,
                    color: i <= _stars ? taxi : muted),
              ),
          ]),
          const SizedBox(height: 12),
          ActionButton(tr('done'), () async {
            if (_stars > 0) await widget.rides.rate(r.id, _stars);
            widget.onDone();
          }, key: const Key('done')),
        ];
      case RideStatus.cancelled:
        if (_iCancelled) return [Heading(tr('cancelled'))];
        return [
          _gaveUp || r.driverId == null
              ? Heading(tr('noDriver'), hint: tr('noDriverHint'))
              : Heading(tr('driverCancelled')),
          const SizedBox(height: 16),
          ActionButton(tr('done'), () async => widget.onDone(),
              key: const Key('done')),
        ];
    }
  }

  Widget _fareRow() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(children: [
          Expanded(
              child: Text(tr('cash'), style: const TextStyle(color: muted))),
          Text(money(r.fare), style: Theme.of(context).textTheme.titleMedium),
        ]),
      );

  List<Widget> _driver() => [
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: Text(r.car ?? '',
                  style: Theme.of(context).textTheme.titleMedium)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                border: Border.all(color: ink, width: 2),
                borderRadius: BorderRadius.circular(6)),
            child: Text(r.plate ?? '',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ]),
        _fareRow(),
        if (r.driverPhone != null) ContactButtons(r.driverPhone!),
      ];
}
