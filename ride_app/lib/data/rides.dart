import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../core/geo.dart';
import '../core/iraq.dart';
import 'models.dart';

class RideTaken implements Exception {}

const _wait = Duration(seconds: 20);

/// Requests older than this are ignored by drivers.
const requestLifetime = Duration(minutes: 5);

/// All ride reads and writes. Changes go through transactions, so they fail
/// clearly without internet and two drivers can't take the same ride.
class Rides {
  Rides(this.me, {FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final Profile me;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _rides =>
      _db.collection('rides');

  /// My rides, newest first. The active one (if any) is among them.
  Stream<List<Ride>> mine() => _rides
      .where(me.role.name == 'rider' ? 'riderId' : 'driverId',
          isEqualTo: me.uid)
      .snapshots()
      .map((s) => s.docs.map(Ride.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime.now())
            .compareTo(a.createdAt ?? DateTime.now())));

  // ---- Rider

  Future<String> request({
    required Place pickup,
    required Place dropoff,
    required Vehicle vehicle,
    required RoutePlan route,
  }) async {
    final doc = _rides.doc();
    await _db.runTransaction((tx) async {
      tx.set(doc, {
        'riderId': me.uid,
        'riderName': me.name,
        'pickup': pickup.toMap(),
        'dropoff': dropoff.toMap(),
        'vehicle': vehicle.id,
        'fare': fareIqd(vehicle, route.km, route.minutes),
        'km': route.km,
        'minutes': route.minutes,
        'status': RideStatus.requested.name,
        'driverId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Kept apart so only the driver who accepts can read the number.
      tx.set(doc.collection('contact').doc('rider'), {'phone': me.phone});
    }).timeout(_wait);
    return doc.id;
  }

  Future<void> rate(String id, int stars) =>
      _rides.doc(id).update({'rating': stars}).timeout(_wait);

  /// Online drivers near a point, for the cars on the rider's map.
  Stream<List<LatLng>> driversNear(LatLng p) => _db
          .collection('drivers')
          .where('online', isEqualTo: true)
          .snapshots()
          .map((s) {
        final now = DateTime.now();
        final out = <LatLng>[];
        for (final d in s.docs) {
          final m = d.data();
          final at = (m['updatedAt'] as Timestamp?)?.toDate();
          if (m['lat'] == null || m['lng'] == null) continue;
          if (at != null && now.difference(at).inMinutes > 3) continue;
          final where = LatLng(
              (m['lat'] as num).toDouble(), (m['lng'] as num).toDouble());
          if (kmBetween(p, where) <= searchRadiusKm) out.add(where);
        }
        return out;
      });

  // ---- Driver

  /// Rides waiting for a driver.
  Stream<List<Ride>> waiting() => _rides
      .where('status', isEqualTo: RideStatus.requested.name)
      .snapshots()
      .map((s) => s.docs.map(Ride.fromDoc).toList());

  Future<void> goOnline(LatLng at) => _db.collection('drivers').doc(me.uid).set({
        'online': true,
        'vehicle': me.vehicle,
        'lat': at.latitude,
        'lng': at.longitude,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_wait);

  Future<void> goOffline() => _db.collection('drivers').doc(me.uid).set({
        'online': false,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_wait);

  /// Sends the driver's position; the rider sees it move on an active ride.
  void report(LatLng at, {String? rideId}) {
    _db.collection('drivers').doc(me.uid).update({
      'lat': at.latitude,
      'lng': at.longitude,
      'updatedAt': FieldValue.serverTimestamp(),
    }).catchError((_) {});
    if (rideId != null) {
      _rides.doc(rideId).update({
        'driverLat': at.latitude,
        'driverLng': at.longitude,
      }).catchError((_) {});
    }
  }

  Future<void> accept(String id, LatLng at) => _db.runTransaction((tx) async {
        final ref = _rides.doc(id);
        final now = await tx.get(ref);
        if (now.data()?['status'] != RideStatus.requested.name) {
          throw RideTaken();
        }
        tx.update(ref, {
          'status': RideStatus.accepted.name,
          'driverId': me.uid,
          'driverName': me.name,
          'driverPhone': me.phone,
          'car': me.car,
          'plate': me.plate,
          'driverLat': at.latitude,
          'driverLng': at.longitude,
          'acceptedAt': FieldValue.serverTimestamp(),
        });
      }).timeout(_wait);

  Future<String?> riderPhone(String id) async {
    final d = await _rides
        .doc(id)
        .collection('contact')
        .doc('rider')
        .get()
        .timeout(_wait);
    return d.data()?['phone'] as String?;
  }

  // ---- Both

  /// arrived, started, completed (driver) or cancelled (either side).
  Future<void> moveTo(String id, RideStatus next) =>
      _db.runTransaction((tx) async {
        final ref = _rides.doc(id);
        await tx.get(ref);
        tx.update(ref, {
          'status': next.name,
          '${next.name}At': FieldValue.serverTimestamp(),
          if (next == RideStatus.cancelled) 'cancelledBy': me.role.name,
        });
      }).timeout(_wait);
}
