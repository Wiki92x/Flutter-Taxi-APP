import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'iraq.dart';

class Place {
  const Place(this.point, this.address);
  final LatLng point;
  final String address;

  Map<String, dynamic> toMap() =>
      {'lat': point.latitude, 'lng': point.longitude, 'address': address};

  factory Place.fromMap(Map<String, dynamic> m) => Place(
      LatLng((m['lat'] as num).toDouble(), (m['lng'] as num).toDouble()),
      m['address'] as String? ?? '');
}

class RoutePlan {
  const RoutePlan(this.points, this.km, this.minutes);
  final List<LatLng> points;
  final double km;
  final double minutes;
}

const _headers = {'User-Agent': 'AhmadTaxi/1.0 (com.ahmadtaxi)'};

/// Road route. If the route service can't be reached the ride still works
/// with a straight line and a road-length estimate.
Future<RoutePlan> planRoute(LatLng a, LatLng b) async {
  try {
    final uri = Uri.parse('https://router.project-osrm.org/route/v1/driving/'
        '${a.longitude},${a.latitude};${b.longitude},${b.latitude}'
        '?overview=full&geometries=geojson');
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (res.statusCode == 200) {
      final route = (jsonDecode(res.body)['routes'] as List).first as Map;
      final points = [
        for (final c in route['geometry']['coordinates'] as List)
          LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())
      ];
      if (points.length > 1) {
        return RoutePlan(points, (route['distance'] as num) / 1000,
            (route['duration'] as num) / 60);
      }
    }
  } catch (_) {/* use the estimate below */}
  final km = kmBetween(a, b) * 1.3;
  return RoutePlan([a, b], km, km / 30 * 60);
}

/// Search for places inside Iraq, nearest first.
Future<List<Place>> searchPlaces(String query, LatLng near) async {
  final (w, s, e, n) = iraqBounds;
  final uri = Uri.https('photon.komoot.io', '/api/', {
    'q': query,
    'limit': '8',
    'lat': '${near.latitude}',
    'lon': '${near.longitude}',
    'bbox': '$w,$s,$e,$n',
  });
  final res =
      await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
  if (res.statusCode != 200) throw Exception('search ${res.statusCode}');
  return _places(res.body);
}

/// The name of a spot on the map, or null if there isn't one.
Future<String?> addressOf(LatLng p) async {
  try {
    final uri = Uri.https('photon.komoot.io', '/reverse',
        {'lat': '${p.latitude}', 'lon': '${p.longitude}'});
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) return null;
    final found = _places(res.body);
    return found.isEmpty ? null : found.first.address;
  } catch (_) {
    return null;
  }
}

List<Place> _places(String body) {
  final out = <Place>[];
  for (final f in jsonDecode(body)['features'] as List) {
    final c = f['geometry']['coordinates'] as List;
    final p = f['properties'] as Map;
    final parts = <String>{
      for (final k in ['name', 'street', 'district', 'city', 'state'])
        if (p[k] is String && (p[k] as String).isNotEmpty) p[k] as String
    };
    if (parts.isEmpty) continue;
    out.add(Place(LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
        parts.take(3).join(', ')));
  }
  return out;
}

enum LocationProblem { off, denied, notFound }

class LocationFailure implements Exception {
  const LocationFailure(this.problem);
  final LocationProblem problem;
}

Future<void> ensureLocationAllowed() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationFailure(LocationProblem.off);
  }
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
    throw const LocationFailure(LocationProblem.denied);
  }
}

Future<LatLng> whereAmI() async {
  await ensureLocationAllowed();
  try {
    final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)));
    return LatLng(p.latitude, p.longitude);
  } on TimeoutException {
    final last = await Geolocator.getLastKnownPosition();
    if (last == null) throw const LocationFailure(LocationProblem.notFound);
    return LatLng(last.latitude, last.longitude);
  }
}

/// Keeps reporting while the driver is in Google Maps, through a foreground
/// service with a visible notification.
Stream<LatLng> driverPositions(String title, String text) =>
    Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        intervalDuration: const Duration(seconds: 4),
        foregroundNotificationConfig: ForegroundNotificationConfig(
          notificationTitle: title,
          notificationText: text,
          enableWakeLock: true,
        ),
      ),
    ).map((p) => LatLng(p.latitude, p.longitude));
