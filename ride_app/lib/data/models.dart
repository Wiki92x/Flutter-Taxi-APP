import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

import '../core/config.dart';
import '../core/geo.dart';

class Profile {
  const Profile({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    this.car,
    this.plate,
    this.vehicle,
  });
  final String uid;
  final Role role;
  final String name;
  final String phone;
  final String? car;
  final String? plate;
  final String? vehicle;

  Map<String, dynamic> toMap() => {
        'role': role.name,
        'name': name,
        'phone': phone,
        if (role == Role.driver) ...{
          'car': car,
          'plate': plate,
          'vehicle': vehicle,
        },
      };

  factory Profile.fromMap(String uid, Map<String, dynamic> m) => Profile(
        uid: uid,
        role: m['role'] == 'driver' ? Role.driver : Role.rider,
        name: m['name'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        car: m['car'] as String?,
        plate: m['plate'] as String?,
        vehicle: m['vehicle'] as String?,
      );
}

enum RideStatus { requested, accepted, arrived, started, completed, cancelled }

class Ride {
  const Ride({
    required this.id,
    required this.riderId,
    required this.riderName,
    required this.pickup,
    required this.dropoff,
    required this.vehicle,
    required this.fare,
    required this.km,
    required this.minutes,
    required this.status,
    this.createdAt,
    this.driverId,
    this.driverName,
    this.driverPhone,
    this.car,
    this.plate,
    this.driverAt,
    this.cancelledBy,
    this.rating,
  });

  final String id;
  final String riderId;
  final String riderName;
  final Place pickup;
  final Place dropoff;
  final String vehicle;
  final int fare;
  final double km;
  final double minutes;
  final RideStatus status;
  final DateTime? createdAt;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final String? car;
  final String? plate;
  final LatLng? driverAt;
  final String? cancelledBy;
  final int? rating;

  bool get isActive =>
      status != RideStatus.completed && status != RideStatus.cancelled;

  factory Ride.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    final lat = m['driverLat'] as num?, lng = m['driverLng'] as num?;
    return Ride(
      id: d.id,
      riderId: m['riderId'] as String,
      riderName: m['riderName'] as String? ?? '',
      pickup: Place.fromMap(Map<String, dynamic>.from(m['pickup'] as Map)),
      dropoff: Place.fromMap(Map<String, dynamic>.from(m['dropoff'] as Map)),
      vehicle: m['vehicle'] as String? ?? 'economy',
      fare: (m['fare'] as num).toInt(),
      km: (m['km'] as num).toDouble(),
      minutes: (m['minutes'] as num).toDouble(),
      status: RideStatus.values.byName(m['status'] as String),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      driverId: m['driverId'] as String?,
      driverName: m['driverName'] as String?,
      driverPhone: m['driverPhone'] as String?,
      car: m['car'] as String?,
      plate: m['plate'] as String?,
      driverAt:
          lat == null || lng == null ? null : LatLng(lat.toDouble(), lng.toDouble()),
      cancelledBy: m['cancelledBy'] as String?,
      rating: (m['rating'] as num?)?.toInt(),
    );
  }
}
