import 'dart:async';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import '../../../main_driver.dart'; // for driverSocketService

class LiveRideTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> ride;

  const LiveRideTrackingScreen({super.key, required this.ride});

  @override
  State<LiveRideTrackingScreen> createState() => _LiveRideTrackingScreenState();
}

class _LiveRideTrackingScreenState extends State<LiveRideTrackingScreen> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  Location location = Location();
  StreamSubscription<LocationData>? _locationSub;
  LatLng? _driverLatLng;
  LatLng? _riderLatLng;

  @override
  void initState() {
    super.initState();
    _initDriverLocation();
    _listenToRiderUpdates();
  }

  Future<void> _initDriverLocation() async {
    final locData = await location.getLocation();
    _driverLatLng = LatLng(locData.latitude!, locData.longitude!);
    _updateMarkers();

    _locationSub = location.onLocationChanged.listen((newLoc) {
      setState(() {
        _driverLatLng = LatLng(newLoc.latitude!, newLoc.longitude!);
        _updateMarkers();
        _animateCamera(_driverLatLng!);
      });
    });
  }

  void _listenToRiderUpdates() {
    driverSocketService.setRiderLocationListener((data) {
      setState(() {
        _riderLatLng = LatLng(data['lat'], data['lng']);
        _updateMarkers();
        _updatePolyline();
      });
    });
  }

  void _updateMarkers() {
    _markers.clear();
    if (_driverLatLng != null) {
      _markers.add(Marker(
        markerId: const MarkerId('driver'),
        position: _driverLatLng!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ));
    }
    if (_riderLatLng != null) {
      _markers.add(Marker(
        markerId: const MarkerId('rider'),
        position: _riderLatLng!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
      ));
    }
  }

  void _updatePolyline() {
    if (_driverLatLng == null || _riderLatLng == null) return;
    _polylines.clear();
    _polylines.add(Polyline(
      polylineId: const PolylineId('route'),
      points: [_driverLatLng!, _riderLatLng!],
      color: Colors.blue,
      width: 5,
    ));
  }

  void _animateCamera(LatLng position) {
    _mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 15),
      ),
    );
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _driverLatLng ?? const LatLng(0, 0),
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            top: 50,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withAlphaValue(0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tracking rider...',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          )
        ],
      ),
    );
  }
}