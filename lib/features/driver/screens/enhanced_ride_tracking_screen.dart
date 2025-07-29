import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/location/location_service.dart';
import '../../../services/ride_socket_service.dart';
import '../../../main_driver.dart';
import '../../../utils/app_logger_fixed.dart';

class EnhancedRideTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> rideData;

  const EnhancedRideTrackingScreen({super.key, required this.rideData});

  @override
  State<EnhancedRideTrackingScreen> createState() => _EnhancedRideTrackingScreenState();
}

class _EnhancedRideTrackingScreenState extends State<EnhancedRideTrackingScreen> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  final LocationService _locationService = LocationService();
  StreamSubscription<Position>? _locationSubscription;
  Position? _currentPosition;

  LatLng? _pickupLocation;
  LatLng? _dropoffLocation;
  LatLng? _riderLocation;

  String _driverId = '';
  String _rideStatus = 'en_route_to_pickup';
  double _distanceToPickup = 0.0;
  double _distanceToDropoff = 0.0;
  String _estimatedTime = '...';

  @override
  void initState() {
    super.initState();
    _initializeTracking();
  }

  Future<void> _initializeTracking() async {
    AppLogger.enter('_initializeTracking', tag: 'EnhancedRideTracking');
    
    final prefs = await SharedPreferences.getInstance();
    _driverId = prefs.getString('userId') ?? '';
    if (_driverId.isEmpty) {
      _showError('❌ Driver ID missing from session');
      return;
    }
    
    // Store the current ride ID in the ride state service
    String? rideId = widget.rideData['rideId'];
    if (rideId != null) {
      AppLogger.info('Setting current ride ID: $rideId', tag: 'EnhancedRideTracking');
      rideStateService.currentRideId = rideId;
    } else {
      AppLogger.warning('No ride ID provided in ride data', tag: 'EnhancedRideTracking');
    }

    final hasPermission = await _locationService.requestLocationPermission();
    if (!hasPermission) {
      _showError('❌ Location permission denied');
      return;
    }

    _pickupLocation = LatLng(
      widget.rideData['lat']?.toDouble() ?? 0.0,
      widget.rideData['lng']?.toDouble() ?? 0.0,
    );
    
    // Get dropoff location from ride data if available, otherwise approximate
    if (widget.rideData['dropoffLat'] != null && widget.rideData['dropoffLng'] != null) {
      _dropoffLocation = LatLng(
        widget.rideData['dropoffLat']?.toDouble() ?? 0.0,
        widget.rideData['dropoffLng']?.toDouble() ?? 0.0,
      );
    } else {
      // Fallback to approximation if not provided
      _dropoffLocation = LatLng(
        _pickupLocation!.latitude + 0.018,
        _pickupLocation!.longitude + 0.018,
      );
    }
    
    AppLogger.info('Pickup: ${_pickupLocation!.latitude},${_pickupLocation!.longitude}', 
        tag: 'EnhancedRideTracking');
    AppLogger.info('Dropoff: ${_dropoffLocation!.latitude},${_dropoffLocation!.longitude}', 
        tag: 'EnhancedRideTracking');

    _startLocationTracking();
    _setupSocketListeners();
    
    AppLogger.exit('_initializeTracking', tag: 'EnhancedRideTracking');
  }

  void _startLocationTracking() {
    AppLogger.info('Starting location tracking', tag: 'EnhancedRideTracking');
    
    _locationSubscription = _locationService.getLocationStream().listen(
      (position) {
        _currentPosition = position;
        
        AppLogger.trace('Location update: ${position.latitude},${position.longitude}', 
            tag: 'EnhancedRideTracking');
        
        _updateMarkersAndPolylines();
        _updateDistancesAndETA();
        _sendLocationUpdate();
        _checkProximityStatus();
      },
      onError: (error) {
        AppLogger.error('❌ Location error: $error', tag: 'EnhancedRideTracking');
        _showError('❌ Location error: $error');
      },
    );
  }

  // Helper methods for socket functionality
  void _setupRiderLocationListener(Function(dynamic) callback) {
    rideSocketService.socket?.on('riderLocationUpdate', (data) {
      callback(data);
    });
  }

  void _sendLocationUpdate() {
    if (_currentPosition != null && _driverId.isNotEmpty) {
      final payload = {
        'driverId': _driverId,
        'lat': _currentPosition!.latitude,
        'lng': _currentPosition!.longitude,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      // Update the ride state service first so the socket service can use it
      rideStateService.updateDriverLocation(_currentPosition!);
      
      // Let the rideSocketService handle the emission
      AppLogger.debug('Sending driver location update', tag: 'EnhancedRideTracking');
      
      // Directly emit for this specific screen
      rideSocketService.socket?.emit('updateDriverLocation', payload);
      
      AppLogger.trace('📤 Driver Emit → lat: ${_currentPosition!.latitude}, lng: ${_currentPosition!.longitude}', 
          tag: 'EnhancedRideTracking');
    }
  }

  void _setupSocketListeners() {
    // Set up direct listener for rider location updates
    rideSocketService.socket?.on('riderLocationUpdate', (data) {
      AppLogger.trace('📍 Received rider location update', tag: 'EnhancedRideTracking');
      final lat = data['lat'];
      final lng = data['lng'];
      if (lat != null && lng != null) {
        setState(() {
          _riderLocation = LatLng(lat.toDouble(), lng.toDouble());
        });
        _updateMarkersAndPolylines();
      }
    });
  }

  void _updateMarkersAndPolylines() {
    _markers.clear();
    _polylines.clear();

    if (_currentPosition != null) {
      _markers.add(Marker(
        markerId: const MarkerId('driver'),
        position: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'You'),
      ));
    }

    if (_pickupLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(title: 'Pickup', snippet: widget.rideData['pickupLocation'] ?? ''),
      ));
    }

    if (_dropoffLocation != null && _rideStatus != 'en_route_to_pickup') {
      _markers.add(Marker(
        markerId: const MarkerId('dropoff'),
        position: _dropoffLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'Dropoff', snippet: widget.rideData['dropoffLocation'] ?? ''),
      ));
    }

    if (_riderLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('rider'),
        position: _riderLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'Rider'),
      ));
    }

    if (_currentPosition != null) {
      final LatLng current = LatLng(_currentPosition!.latitude, _currentPosition!.longitude);
      final LatLng destination = _rideStatus == 'in_progress' ? _dropoffLocation! : _pickupLocation!;
      _polylines.add(Polyline(
        polylineId: const PolylineId('route'),
        points: [current, destination],
        color: Colors.blue,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ));
    }

    setState(() {});
  }

  Future<void> _updateDistancesAndETA() async {
    if (_currentPosition == null) return;

    final LatLng current = LatLng(_currentPosition!.latitude, _currentPosition!.longitude);

    if (_rideStatus == 'en_route_to_pickup') {
      _distanceToPickup = await _locationService.calculateDistance(current, _pickupLocation!);
      _estimatedTime = '${(_distanceToPickup / 1000 / 30 * 60).ceil()} min';
    } else if (_rideStatus == 'in_progress') {
      _distanceToDropoff = await _locationService.calculateDistance(current, _dropoffLocation!);
      _estimatedTime = '${(_distanceToDropoff / 1000 / 30 * 60).ceil()} min';
    }

    setState(() {});
  }

  void _checkProximityStatus() {
    if (_currentPosition == null) return;

    final LatLng current = LatLng(_currentPosition!.latitude, _currentPosition!.longitude);

    if (_rideStatus == 'en_route_to_pickup') {
      final distance = Geolocator.distanceBetween(
        current.latitude, current.longitude,
        _pickupLocation!.latitude, _pickupLocation!.longitude,
      );

      // Only log proximity when getting close
      if (distance < 200) {
        AppLogger.trace('🚕 Distance to pickup: ${distance.round()}m', tag: 'EnhancedRideTracking');
      }

      if (distance < 50 && _rideStatus != 'arrived_at_pickup') {
        _handleStatusChange('arrived_at_pickup');
      }
    } else if (_rideStatus == 'in_progress') {
      final distance = Geolocator.distanceBetween(
        current.latitude, current.longitude,
        _dropoffLocation!.latitude, _dropoffLocation!.longitude,
      );
      
      // Only log proximity when getting close
      if (distance < 200) {
        AppLogger.trace('🚕 Distance to dropoff: ${distance.round()}m', tag: 'EnhancedRideTracking');
      }
    }
  }

  void _handleStatusChange(String newStatus) {
    setState(() => _rideStatus = newStatus);
    
    String? rideId = widget.rideData['rideId'];
    
    if (rideId == null) {
      _showError('❌ Missing ride ID');
      return;
    }
    
    if (newStatus == 'arrived_at_pickup') {
      AppLogger.info('Driver arrived at pickup location for ride $rideId', tag: 'EnhancedRideTracking');
      rideSocketService.notifyDriverArrived(rideId);
      _showStatus('✅ Arrived at pickup point');
    }
    else if (newStatus == 'in_progress') {
      AppLogger.info('Starting ride $rideId', tag: 'EnhancedRideTracking');
      rideSocketService.startRide(rideId);
      _showStatus('🚘 Ride started');
    } 
    else if (newStatus == 'completed') {
      AppLogger.info('Completing ride $rideId', tag: 'EnhancedRideTracking');
      rideSocketService.completeRide(rideId);
      _showStatus('🏁 Ride completed');
      _completeRide();
    }
  }

  void _completeRide() {
    // Reset the ride state before navigating away
    rideStateService.resetRideState();
    AppLogger.info('Navigating back to dashboard', tag: 'EnhancedRideTracking');
    Navigator.of(context).pushReplacementNamed('/driver-dashboard');
  }

  void _showStatus(String message) {
    AppLogger.info(message, tag: 'EnhancedRideTracking');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)), 
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showError(String message) {
    AppLogger.error(message, tag: 'EnhancedRideTracking');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)), 
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    AppLogger.info('Disposing EnhancedRideTrackingScreen', tag: 'EnhancedRideTracking');
    _locationSubscription?.cancel();
    
    // Clean up socket listeners if necessary
    rideSocketService.socket?.off('riderLocationUpdate');
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _pickupLocation ?? const LatLng(0, 0),
            zoom: 15,
          ),
          onMapCreated: (controller) => _mapController = controller,
          markers: _markers,
          polylines: _polylines,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
        ),
        _buildStatusCard(),
        _buildActionButtons(),
      ]),
    );
  }

  Widget _buildStatusCard() {
    return Positioned(
      top: 60,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black12)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${_rideStatus.replaceAll('_', ' ').toUpperCase()}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('ETA: $_estimatedTime'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    if (_rideStatus == 'arrived_at_pickup') {
      return Positioned(
        bottom: 40,
        left: 20,
        right: 20,
        child: ElevatedButton(
          onPressed: () => _handleStatusChange('in_progress'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          child: const Text('Start Ride'),
        ),
      );
    }
    if (_rideStatus == 'in_progress') {
      return Positioned(
        bottom: 40,
        left: 20,
        right: 20,
        child: ElevatedButton(
          onPressed: () => _handleStatusChange('completed'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
          child: const Text('Complete Ride'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}