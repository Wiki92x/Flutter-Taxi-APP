import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import 'package:ahmed_taxi_clean/services/ride_socket_service.dart';
import 'package:ahmed_taxi_clean/features/rider/widgets/location_search_widget.dart';
import 'package:ahmed_taxi_clean/utils/app_logger_fixed.dart';
import '../../../main_rider.dart';

class RiderHomeScreen extends StatefulWidget {
  const RiderHomeScreen({super.key});

  @override
  State<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends State<RiderHomeScreen> {
  // Use the shared socket service from main_rider.dart
  String _rideStatusMessage = '';
  GoogleMapController? _mapController;
  LatLng? _currentLocation;

  LatLng? _pickupLatLng;
  LatLng? _dropoffLatLng;
  String _pickupAddress = '';
  String _dropoffAddress = '';
  
  // Nearby drivers
  Set<Marker> _driverMarkers = {};
  Timer? _nearbyDriversTimer;
  
  // BitmapDescriptor for driver marker
  BitmapDescriptor? driverIcon;

  @override
  void initState() {
    super.initState();
    _initLocationFlow();
    _setupSocket();
    _loadDriverIcon();
    
    // Start periodic nearby drivers check
    _startNearbyDriversTimer();
  }
  
  void _initLocationFlow() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _rideStatusMessage = 'Location permissions are denied';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _rideStatusMessage = 'Location permissions are permanently denied';
        });
        return;
      }

      // Get the current position
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });

      // Set up position stream for updates
      Geolocator.getPositionStream().listen((Position position) {
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
        });
      });
    } catch (e) {
      AppLogger.error('Error getting location: $e', tag: 'RiderHome');
      setState(() {
        _rideStatusMessage = 'Error getting location: $e';
      });
    }
  }
  
  void _loadDriverIcon() async {
    driverIcon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(24, 24)),
      'assets/icons/taxi_marker.png',
    );
  }
  
  void _startNearbyDriversTimer() {
    // Cancel any existing timer
    _nearbyDriversTimer?.cancel();
    
    // Request nearby drivers immediately
    _requestNearbyDrivers();
    
    // Then schedule periodic updates
    _nearbyDriversTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _requestNearbyDrivers();
    });
  }
  
  void _requestNearbyDrivers() {
    if (_currentLocation != null) {
      AppLogger.info('Requesting nearby drivers', tag: 'RiderHome');
      rideSocketService.getNearbyDrivers(
        _currentLocation!.latitude,
        _currentLocation!.longitude,
      );
    }
  }

  void _setupSocket() {
    // Socket should already be connected in main_rider.dart
    
    // Update local UI based on socket events
    rideSocketService.onRideAccepted = (data) {
      AppLogger.info('Ride accepted: ${data['driverId']}', tag: 'RiderHome');
      setState(() {
        _rideStatusMessage = 'Driver ${data['driverId']} accepted your ride!';
      });
    };

    // Set up socket connection callbacks
    rideSocketService.onConnectionStatusChanged = (status) {
      AppLogger.info('Socket connection status: $status', tag: 'RiderHome');
      setState(() => _rideStatusMessage = status);
    };
    
    rideSocketService.onError = (error) {
      AppLogger.error('Socket error: $error', tag: 'RiderHome');
      setState(() => _rideStatusMessage = 'Socket error: $error');
    };
    
    // Set up nearby drivers callback
    rideSocketService.onNearbyDriversReceived = (drivers) {
      AppLogger.info('Received ${drivers.length} nearby drivers', tag: 'RiderHome');
      _updateDriverMarkers(drivers);
    };
  }
  
  void _updateDriverMarkers(List<dynamic> drivers) {
    setState(() {
      _driverMarkers = {};
      
      for (var driver in drivers) {
        final driverId = driver['driverId'];
        final lat = driver['latitude'];
        final lng = driver['longitude'];
        
        _driverMarkers.add(
          Marker(
            markerId: MarkerId('driver-$driverId'),
            position: LatLng(lat, lng),
            icon: driverIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
            infoWindow: InfoWindow(title: 'Driver $driverId'),
          ),
        );
      }
      
      if (drivers.isNotEmpty) {
        _rideStatusMessage = '${drivers.length} drivers nearby';
      }
    });
  }

  void _confirmBooking() {
    if (_pickupLatLng == null || _dropoffLatLng == null) {
      setState(() => _rideStatusMessage = 'Please select both locations');
      return;
    }

    final payload = {
      'pickupLocation': _pickupAddress,
      'dropoffLocation': _dropoffAddress,
      'pickupLat': _pickupLatLng!.latitude,
      'pickupLng': _pickupLatLng!.longitude,
      'dropoffLat': _dropoffLatLng!.latitude,
      'dropoffLng': _dropoffLatLng!.longitude,
      'riderId': 'rider-123',
    };

    // Use the unified socket service 
    rideSocketService.requestRide(payload);
    AppLogger.info('Ride request sent for pickup: $_pickupAddress', tag: 'RiderHome');
    setState(() => _rideStatusMessage = 'Searching for drivers...');
  }

  void _calculateRoute(LatLng pickup, LatLng dropoff) async {
    if (_mapController == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        pickup.latitude < dropoff.latitude ? pickup.latitude : dropoff.latitude,
        pickup.longitude < dropoff.longitude ? pickup.longitude : dropoff.longitude,
      ),
      northeast: LatLng(
        pickup.latitude > dropoff.latitude ? pickup.latitude : dropoff.latitude,
        pickup.longitude > dropoff.longitude ? pickup.longitude : dropoff.longitude,
      ),
    );

    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
  }

  @override
  void dispose() {
    _nearbyDriversTimer?.cancel();
    // Socket will be managed by main_rider.dart
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Book a Ride'),
      body: _currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation!,
                    zoom: 14,
                  ),
                  myLocationEnabled: true,
                  markers: _driverMarkers,
                  onMapCreated: (controller) {
                    _mapController = controller;
                    _mapController!.animateCamera(
                      CameraUpdate.newLatLngZoom(_currentLocation!, 15),
                    );
                  },
                ),
                Positioned(
                  top: 20,
                  left: 16,
                  right: 16,
                  child: Column(
                    children: [
                      _buildLocationSelector(),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _confirmBooking,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Confirm Booking',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_rideStatusMessage.isNotEmpty)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        _rideStatusMessage,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildLocationSelector() {
    return LocationSearchWidget(
      onPickupSelected: (address, latLng) {
        _pickupAddress = address;
        _pickupLatLng = latLng;
      },
      onDropoffSelected: (address, latLng) {
        _dropoffAddress = address;
        _dropoffLatLng = latLng;

        if (_pickupLatLng != null && _dropoffLatLng != null) {
          _calculateRoute(_pickupLatLng!, _dropoffLatLng!);
        }
      },
      onRouteReady: _calculateRoute,
    );
  }
}