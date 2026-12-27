import 'package:flutter/material.dart';

import '../core/errors.dart';
import '../data/models.dart';
import '../data/rides.dart';
import '../ui/widgets.dart';
import 'booking.dart';
import 'rider_ride.dart';

/// Shows booking, or the ride in progress, or its receipt.
class RiderHome extends StatefulWidget {
  const RiderHome({super.key, required this.me, required this.onSignOut});
  final Profile me;
  final Future<void> Function() onSignOut;

  @override
  State<RiderHome> createState() => _RiderHomeState();
}

class _RiderHomeState extends State<RiderHome> {
  late final _rides = Rides(widget.me);
  late final _mine = _rides.mine().asBroadcastStream();

  /// The ride seen while active, kept on screen after it ends.
  String? _following;

  /// Rides the rider is done with. The database can still send an older
  /// state of them for a moment after a cancel.
  final _closed = <String>{};

  @override
  Widget build(BuildContext context) => Scaffold(
        body: StreamBuilder<List<Ride>>(
          stream: _mine,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                  child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(errorText(snap.error!),
                          textAlign: TextAlign.center)));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            Ride? ride;
            final rides = snap.data!.where((r) => !_closed.contains(r.id));
            for (final r in rides) {
              if (r.isActive) {
                ride = r;
                _following = r.id;
                break;
              }
            }
            if (ride == null && _following != null) {
              for (final r in rides) {
                if (r.id == _following) ride = r;
              }
            }
            final menu = AccountMenu(
                trips: _rides.mine,
                onSignOut: ride != null && ride.isActive
                    ? null
                    : widget.onSignOut);
            if (ride == null) {
              return Booking(rides: _rides, menu: menu);
            }
            return RiderRide(
              key: ValueKey(ride.id),
              ride: ride,
              rides: _rides,
              menu: menu,
              onDone: () => setState(() {
                _closed.add(ride!.id);
                _following = null;
              }),
            );
          },
        ),
      );
}

/// Minutes for a car to cover a straight-line distance in city traffic.
int cityMinutes(double straightKm) =>
    (straightKm * 1.3 / 28 * 60).ceil().clamp(1, 999);

