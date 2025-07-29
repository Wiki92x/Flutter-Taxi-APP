import 'package:latlong2/latlong.dart' as lat_lng;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class StopPoint {
  final String id;
  final String address;
  final LatLng location;
  final String? note;
  final StopPointType type;
  
  StopPoint({
    required this.id,
    required this.address,
    required this.location,
    this.note,
    this.type = StopPointType.intermediate,
  });
  
  factory StopPoint.fromJson(Map<String, dynamic> json) {
    return StopPoint(
      id: json['id'],
      address: json['address'],
      location: LatLng(json['latitude'], json['longitude']),
      note: json['note'],
      type: StopPointType.values.firstWhere(
        (e) => e.toString() == 'StopPointType.${json['type']}',
        orElse: () => StopPointType.intermediate,
      ),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'address': address,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'note': note,
      'type': type.toString().split('.').last,
    };
  }
}

enum StopPointType { pickup, dropoff, intermediate }

class RideRoute {
  final StopPoint pickup;
  final StopPoint dropoff;
  final List<StopPoint> intermediateStops;
  final List<LatLng> routePoints; // For the polyline
  final double totalDistanceInMeters;
  final Duration estimatedDuration;
  
  RideRoute({
    required this.pickup,
    required this.dropoff,
    this.intermediateStops = const [],
    required this.routePoints,
    required this.totalDistanceInMeters,
    required this.estimatedDuration,
  });
  
  // Total distance in km, formatted
  String get totalDistance => '${(totalDistanceInMeters / 1000).toStringAsFixed(1)} km';
  
  // Calculate distance for fare estimation
  double get distanceInKm => totalDistanceInMeters / 1000;
  
  // ETA formatted as minutes or hours and minutes
  String get etaFormatted {
    final minutes = estimatedDuration.inMinutes;
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return '$hours hr ${remainingMinutes > 0 ? '$remainingMinutes min' : ''}';
    }
  }
  
  // Gets all stops in order including pickup and dropoff
  List<StopPoint> get allStops {
    final List<StopPoint> stops = [pickup];
    stops.addAll(intermediateStops);
    stops.add(dropoff);
    return stops;
  }
  
  // Calculate the distance matrix between all stops
  // This would typically be done via Google Maps Distance Matrix API in a real app
  Future<Map<String, double>> calculateDistanceMatrix() async {
    final Map<String, double> matrix = {};
    final calc = lat_lng.Distance();
    
    for (int i = 0; i < allStops.length; i++) {
      for (int j = i + 1; j < allStops.length; j++) {
        final start = allStops[i];
        final end = allStops[j];
        final distance = calc.as(
          lat_lng.LengthUnit.Meter, 
          lat_lng.LatLng(start.location.latitude, start.location.longitude),
          lat_lng.LatLng(end.location.latitude, end.location.longitude)
        );
        
        matrix['${start.id}_${end.id}'] = distance;
      }
    }
    
    return matrix;
  }
}
