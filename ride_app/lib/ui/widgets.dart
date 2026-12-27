import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';

import '../core/errors.dart';
import '../core/geo.dart';
import '../core/iraq.dart';
import '../core/lang.dart';
import '../data/models.dart';
import 'theme.dart';

String money(int iqd) => tr('iqd', {'n': withCommas(iqd)});

/// A button that shows progress while its action runs, and any error.
class ActionButton extends StatefulWidget {
  const ActionButton(this.label, this.onPressed,
      {super.key, this.color, this.outlined = false});
  final String label;
  final Future<void> Function()? onPressed;
  final Color? color;
  final bool outlined;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onTap = _busy || widget.onPressed == null ? null : _run;
    final child = _busy
        ? const SizedBox.square(
            dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
        : Text(widget.label, textAlign: TextAlign.center);
    if (widget.outlined) {
      return OutlinedButton(
          onPressed: onTap,
          style: widget.color == null
              ? null
              : OutlinedButton.styleFrom(foregroundColor: widget.color),
          child: child);
    }
    return FilledButton(
        onPressed: onTap,
        style: widget.color == null
            ? null
            : FilledButton.styleFrom(backgroundColor: widget.color),
        child: child);
  }
}

/// The white panel over the bottom of the map.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 10, offset: Offset(0, -4))
          ],
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .62),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      );
}

class Heading extends StatelessWidget {
  const Heading(this.title, {super.key, this.hint});
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(hint!, style: const TextStyle(color: muted, fontSize: 15)),
          ],
        ],
      );
}

/// Pickup above destination, joined by a line.
class TripLines extends StatelessWidget {
  const TripLines(this.pickup, this.dropoff, {super.key});
  final String pickup;
  final String dropoff;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              Icon(Icons.circle, size: 11, color: go),
              Expanded(child: VerticalDivider(width: 11, color: line, thickness: 2)),
              Icon(Icons.square, size: 11, color: taxi),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pickup, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Text(dropoff, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ]),
      );
}

class ContactButtons extends StatelessWidget {
  const ContactButtons(this.phone, {super.key});
  final String phone;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => open(Uri(scheme: 'tel', path: phone)),
            icon: const Icon(Icons.call),
            label: Text(tr('call')),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () =>
                open(Uri.parse('https://wa.me/${phone.substring(1)}')),
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(tr('whatsapp')),
          ),
        ),
      ]);
}

Future<void> open(Uri uri) async {
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> navigateTo(LatLng p) => open(Uri.parse(
    'https://www.google.com/maps/dir/?api=1&travelmode=driving'
    '&destination=${p.latitude},${p.longitude}'));

// ---- Map

class TaxiMap extends StatelessWidget {
  const TaxiMap({
    super.key,
    required this.controller,
    required this.center,
    this.layers = const [],
    this.onReady,
    this.onMoved,
  });
  final MapController controller;
  final LatLng center;
  final List<Widget> layers;
  final VoidCallback? onReady;
  final void Function(LatLng center)? onMoved;

  @override
  Widget build(BuildContext context) => FlutterMap(
        mapController: controller,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 15,
          minZoom: 5,
          maxZoom: 19,
          onMapReady: onReady,
          onPositionChanged: (camera, _) => onMoved?.call(camera.center),
          interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.ahmadtaxi',
            maxNativeZoom: 19,
          ),
          ...layers,
        ],
      );
}

/// OpenStreetMap asks for this credit on every map.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: GestureDetector(
          onTap: () =>
              open(Uri.parse('https://www.openstreetmap.org/copyright')),
          child: Container(
            color: const Color(0xCCFFFFFF),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: const Text('© OpenStreetMap contributors',
                textDirection: TextDirection.ltr,
                style: TextStyle(fontSize: 11, color: ink)),
          ),
        ),
      );
}

Widget routeLayer(List<LatLng> points) => PolylineLayer(polylines: [
      Polyline(
          points: points,
          strokeWidth: 6,
          color: ink,
          borderStrokeWidth: 2,
          borderColor: Colors.white),
    ]);

Marker pickupMarker(LatLng p) => _dot(p, go, BoxShape.circle);
Marker dropoffMarker(LatLng p) => _dot(p, taxi, BoxShape.rectangle);

Marker _dot(LatLng p, Color c, BoxShape shape) => Marker(
      point: p,
      width: 24,
      height: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c,
          shape: shape,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 5)],
        ),
      ),
    );

Marker carMarker(LatLng p, {double heading = 0}) => Marker(
      point: p,
      width: 46,
      height: 46,
      child: Transform.rotate(angle: heading, child: const TaxiCar()),
    );

/// Direction of travel in radians, for turning the car.
double headingOf(LatLng from, LatLng to) => math.atan2(
    (to.longitude - from.longitude) * math.cos(from.latitude * math.pi / 180),
    to.latitude - from.latitude);

void fitMap(MapController c, List<LatLng> points) {
  if (points.isEmpty) return;
  c.fitCamera(CameraFit.coordinates(
      coordinates: points,
      maxZoom: 16,
      padding: const EdgeInsets.fromLTRB(50, 110, 50, 50)));
}

/// A Baghdad taxi from above: white with orange fenders.
class TaxiCar extends StatelessWidget {
  const TaxiCar({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(46), painter: _CarPainter());
}

class _CarPainter extends CustomPainter {
  const _CarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 46);
    final body = RRect.fromRectAndCorners(const Rect.fromLTWH(13, 3, 20, 40),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6));
    canvas.drawRRect(
        body.shift(const Offset(0, 2)),
        Paint()
          ..color = const Color(0x55000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawColor(Colors.white, BlendMode.src);
    final orange = Paint()..color = taxi;
    for (final x in [13.0, 28.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 3, 5, 11), orange);
      canvas.drawRect(Rect.fromLTWH(x, 33, 5, 10), orange);
    }
    canvas.restore();
    final glass = Paint()..color = ink;
    canvas.drawPath(
        Path()
          ..moveTo(15.5, 14)
          ..quadraticBezierTo(23, 10.5, 30.5, 14)
          ..lineTo(28.8, 19)
          ..lineTo(17.2, 19)
          ..close(),
        glass);
    canvas.drawPath(
        Path()
          ..moveTo(17.2, 31)
          ..lineTo(28.8, 31)
          ..lineTo(30, 35)
          ..lineTo(16, 35)
          ..close(),
        glass);
    canvas.drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = ink);
  }

  @override
  bool shouldRepaint(_CarPainter old) => false;
}

/// Map on top, panel below, round buttons floating over the map.
class MapPage extends StatelessWidget {
  const MapPage({
    super.key,
    required this.map,
    required this.panel,
    required this.menu,
    this.overMap,
    this.onLocate,
    this.leading,
  });
  final Widget map;
  final Widget panel;
  final Widget menu;
  final Widget? overMap;
  final VoidCallback? onLocate;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: Stack(children: [
            Positioned.fill(child: map),
            if (overMap != null) Positioned.fill(child: overMap!),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [leading ?? const SizedBox.shrink(), menu],
                ),
              ),
            ),
            if (onLocate != null)
              PositionedDirectional(
                end: 12,
                bottom: 40,
                child: RoundButton(Icons.my_location, onLocate!),
              ),
            const Positioned(left: 0, right: 0, bottom: 14, child: MapCredit()),
          ]),
        ),
        Transform.translate(offset: const Offset(0, -12), child: panel),
      ]);
}

class RoundButton extends StatelessWidget {
  const RoundButton(this.icon, this.onTap, {super.key});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 3,
        shape: const CircleBorder(),
        child: IconButton(
            onPressed: onTap,
            icon: Icon(icon, color: ink),
            iconSize: 24,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48)),
      );
}

class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key, required this.trips, required this.onSignOut});
  final Stream<List<Ride>> Function() trips;
  final Future<void> Function()? onSignOut;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 3,
        shape: const CircleBorder(),
        child: PopupMenuButton<int>(
          key: const Key('menu'),
          icon: const Icon(Icons.menu, color: ink),
          onSelected: (i) async {
            if (i == 0) {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => TripsScreen(trips())));
            } else if (i == 1) {
              await switchLanguage();
            } else {
              try {
                await onSignOut!();
              } catch (e) {
                if (context.mounted) showError(context, e);
              }
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 0, child: Text(tr('trips'))),
            PopupMenuItem(value: 1, child: Text(tr('language'))),
            if (onSignOut != null)
              PopupMenuItem(value: 2, child: Text(tr('signOut'))),
          ],
        ),
      );
}

class TripsScreen extends StatelessWidget {
  const TripsScreen(this.trips, {super.key});
  final Stream<List<Ride>> trips;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('trips'))),
        body: StreamBuilder<List<Ride>>(
          stream: trips,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text(errorText(snap.error!)));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final rides = snap.data!.where((r) => !r.isActive).toList();
            if (rides.isEmpty) return Center(child: Text(tr('noTrips')));
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: rides.length,
              separatorBuilder: (_, _) => const Divider(height: 32),
              itemBuilder: (context, i) {
                final r = rides[i];
                final d = r.createdAt?.toLocal();
                final when = d == null
                    ? ''
                    : '${d.day}/${d.month}/${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(when,
                              style: const TextStyle(color: muted))),
                      Text(
                        r.status == RideStatus.completed
                            ? money(r.fare)
                            : tr('cancelled'),
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: r.status == RideStatus.completed
                                ? ink
                                : muted),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    TripLines(placeName(r.pickup), placeName(r.dropoff)),
                  ],
                );
              },
            );
          },
        ),
      );
}

String placeName(Place p) => p.address.isEmpty ? tr('pinned') : p.address;
