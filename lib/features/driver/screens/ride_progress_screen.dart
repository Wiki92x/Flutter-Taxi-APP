// lib/features/driver/screens/ride_progress_screen.dart

import 'dart:async';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/ride_state_service.dart';
import '../../../main_driver.dart';
import '../../../theme/app_theme_fixed.dart';
import '../../../utils/app_logger_fixed.dart';

class RideProgressScreen extends StatefulWidget {
  final Map<String, dynamic> rideData;

  const RideProgressScreen({super.key, required this.rideData});

  @override
  State<RideProgressScreen> createState() => _RideProgressScreenState();
}

class _RideProgressScreenState extends State<RideProgressScreen> {
  late GoogleMapController _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final RideStateService _rideState = RideStateService();
  
  Location location = Location();
  StreamSubscription<LocationData>? _locationSub;
  LatLng? _driverLocation;
  LatLng? _pickupLocation;
  LatLng? _dropoffLocation;
  
  Timer? _etaTimer;
  String _eta = 'Calculating...';

  @override
  void initState() {
    super.initState();
    AppLogger.enter('RideProgressScreen.initState', tag: 'Driver');
    _initializeRide();
    _setupLocationTracking();
    _startEtaUpdates();
  }

  void _initializeRide() {
    AppLogger.debug('Initializing ride data', tag: 'Driver');
    // Parse pickup and dropoff coordinates
    _pickupLocation = LatLng(
      widget.rideData['lat'] ?? 0.0,
      widget.rideData['lng'] ?? 0.0,
    );
    
    // Mock dropoff location (in real app, get from geocoding)
    _dropoffLocation = const LatLng(25.2048, 55.2708); // Dubai example
    
    // Start the ride
    _rideState.startRide(widget.rideData);
    AppLogger.debug('Ride initialized with pickup at: $_pickupLocation', tag: 'Driver');
  }

  void _setupLocationTracking() async {
    AppLogger.debug('Setting up location tracking', tag: 'Driver');
    try {
      final locData = await location.getLocation();
      _driverLocation = LatLng(locData.latitude!, locData.longitude!);
      _updateMarkers();
      AppLogger.debug('Initial driver location: $_driverLocation', tag: 'Driver');

      _locationSub = location.onLocationChanged.listen((newLoc) {
        if (mounted) {
          setState(() {
            _driverLocation = LatLng(newLoc.latitude!, newLoc.longitude!);
            _updateMarkers();
            _updatePolyline();
          });
        }
      });
    } catch (e) {
      AppLogger.error('Failed to get location', tag: 'Driver', error: e);
      _showError('Could not access location. Please check your device settings.');
    }
  }

  void _startEtaUpdates() {
    AppLogger.debug('Starting ETA updates', tag: 'Driver');
    _etaTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _calculateETA();
    });
    _calculateETA(); // Initial calculation
  }

  void _calculateETA() {
    // Mock ETA calculation - in real app, use Google Directions API
    if (_rideState.currentStatus == RideStatus.heading) {
      setState(() {
        _eta = '${(5 + (DateTime.now().millisecond % 10))} min';
      });
      AppLogger.debug('Updated ETA to pickup: $_eta', tag: 'Driver');
    } else if (_rideState.currentStatus == RideStatus.inProgress) {
      setState(() {
        _eta = '${(15 + (DateTime.now().millisecond % 20))} min';
      });
      AppLogger.debug('Updated ETA to destination: $_eta', tag: 'Driver');
    }
  }

  void _updateMarkers() {
    _markers.clear();
    
    // Driver marker
    if (_driverLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('driver'),
        position: _driverLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: const InfoWindow(title: 'You'),
      ));
    }
    
    // Pickup marker
    if (_pickupLocation != null) {
      _markers.add(Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Pickup Location'),
      ));
    }
    
    // Dropoff marker (only show when in progress)
    if (_dropoffLocation != null && _rideState.currentStatus == RideStatus.inProgress) {
      _markers.add(Marker(
        markerId: const MarkerId('dropoff'),
        position: _dropoffLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Dropoff Location'),
      ));
    }
  }

  void _updatePolyline() {
    _polylines.clear();
    
    // Only draw if we have both locations
    if (_driverLocation != null) {
      if (_rideState.currentStatus == RideStatus.heading && _pickupLocation != null) {
        // Draw route to pickup
        _polylines.add(Polyline(
          polylineId: const PolylineId('route_to_pickup'),
          points: [_driverLocation!, _pickupLocation!],
          color: Colors.blue,
          width: 5,
        ));
      } else if (_rideState.currentStatus == RideStatus.inProgress && _dropoffLocation != null) {
        // Draw route to dropoff
        _polylines.add(Polyline(
          polylineId: const PolylineId('route_to_dropoff'),
          points: [_driverLocation!, _dropoffLocation!],
          color: Colors.green,
          width: 5,
        ));
      }
    }
  }

  void _handleArrivedAtPickup() {
    AppLogger.debug('Driver arrived at pickup', tag: 'Driver');
    _rideState.arrivedAtPickup();
    _showSuccess('Arrival notification sent to rider');
    
    try {
      // Notify backend via socket
      driverSocketService.updateRideStatus(
        rideId: widget.rideData['id'],
        status: 'arrived_at_pickup',
      );
    } catch (e) {
      AppLogger.error('Failed to update ride status', tag: 'Driver', error: e);
    }
  }

  void _handleStartTrip() {
    AppLogger.debug('Starting trip', tag: 'Driver');
    _rideState.startTrip();
    _updateMarkers(); // To show dropoff location
    _updatePolyline(); // To update route to dropoff
    _showSuccess('Trip started');
    
    try {
      // Notify backend via socket
      driverSocketService.updateRideStatus(
        rideId: widget.rideData['id'],
        status: 'in_progress',
      );
    } catch (e) {
      AppLogger.error('Failed to update ride status', tag: 'Driver', error: e);
    }
  }

  void _handleCompleteRide() {
    AppLogger.debug('Completing ride', tag: 'Driver');
    _rideState.completeRide(fare: 15.50); // Mock fare
    
    try {
      // Notify backend via socket
      driverSocketService.updateRideStatus(
        rideId: widget.rideData['id'],
        status: 'completed',
      );
      
      // Show completion dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildCompletionDialog(),
      );
    } catch (e) {
      AppLogger.error('Failed to complete ride', tag: 'Driver', error: e);
      _showError('Error completing ride. Please try again.');
    }
  }

  void _openNavigation() async {
    AppLogger.debug('Opening navigation', tag: 'Driver');
    LatLng destination;
    
    // Choose destination based on ride status
    if (_rideState.currentStatus == RideStatus.heading || _rideState.currentStatus == RideStatus.arrived) {
      destination = _pickupLocation!;
    } else {
      destination = _dropoffLocation!;
    }
    
    try {
      // Create Google Maps URL
      final url = 'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}&travelmode=driving';
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
        AppLogger.debug('Navigation opened successfully', tag: 'Driver');
      } else {
        throw 'Could not launch navigation';
      }
    } catch (e) {
      AppLogger.error('Failed to launch navigation', tag: 'Driver', error: e);
      _showError('Could not open navigation. Please try again.');
    }
  }

  void _callRider() async {
    AppLogger.debug('Calling rider', tag: 'Driver');
    try {
      // In a real app, get the phone number from the backend
      final phoneNumber = '+1234567890'; // Mock phone number
      final url = 'tel:$phoneNumber';
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else {
        throw 'Could not launch phone app';
      }
    } catch (e) {
      AppLogger.error('Failed to call rider', tag: 'Driver', error: e);
      _showError('Could not make phone call. Please try again.');
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),          backgroundColor: AppThemeFixed.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppThemeFixed.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // This creates access to the unified socket service
  get driverSocketService => rideSocketService;
  
  // Helper method to update ride status
  void _updateRideStatus(String rideId, String status) {
    if (rideSocketService.isConnected) {
      switch (status) {
        case 'arrived':
          rideSocketService.notifyDriverArrived(rideId);
          break;
        case 'started':
          rideSocketService.startRide(rideId);
          break;
        case 'completed':
          rideSocketService.completeRide(rideId);
          break;
      }
    }
  }
  
  @override
  void dispose() {
    AppLogger.enter('RideProgressScreen.dispose', tag: 'Driver');
    _etaTimer?.cancel();
    _locationSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Maps as base layer
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _pickupLocation ?? const LatLng(0, 0),
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: true,
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController = controller;
              
              // Apply custom map style
              _mapController.setMapStyle('''
                [
                  {
                    "featureType": "all",
                    "elementType": "labels.text.fill",
                    "stylers": [{"color": "#ffffff"}]
                  },
                  {
                    "featureType": "all",
                    "elementType": "labels.text.stroke",
                    "stylers": [{"color": "#000000"}, {"lightness": 13}]
                  },
                  {
                    "featureType": "administrative",
                    "elementType": "geometry.fill",
                    "stylers": [{"color": "#000000"}]
                  },
                  {
                    "featureType": "administrative",
                    "elementType": "geometry.stroke",
                    "stylers": [{"color": "#144b53"}, {"lightness": 14}, {"weight": 1.4}]
                  },
                  {
                    "featureType": "landscape",
                    "elementType": "all",
                    "stylers": [{"color": "#08304b"}]
                  },
                  {
                    "featureType": "poi",
                    "elementType": "geometry",
                    "stylers": [{"color": "#0c4152"}, {"lightness": 5}]
                  },
                  {
                    "featureType": "road.highway",
                    "elementType": "geometry.fill",
                    "stylers": [{"color": "#000000"}]
                  },
                  {
                    "featureType": "road.highway",
                    "elementType": "geometry.stroke",
                    "stylers": [{"color": "#0b434f"}, {"lightness": 25}]
                  },
                  {
                    "featureType": "road.arterial",
                    "elementType": "geometry.fill",
                    "stylers": [{"color": "#000000"}]
                  },
                  {
                    "featureType": "road.arterial",
                    "elementType": "geometry.stroke",
                    "stylers": [{"color": "#0b3d51"}, {"lightness": 16}]
                  },
                  {
                    "featureType": "road.local",
                    "elementType": "geometry",
                    "stylers": [{"color": "#000000"}]
                  },
                  {
                    "featureType": "transit",
                    "elementType": "all",
                    "stylers": [{"color": "#146474"}]
                  },
                  {
                    "featureType": "water",
                    "elementType": "all",
                    "stylers": [{"color": "#021019"}]
                  }
                ]
              ''');
            },
          ),

          // Status bar at top
          _buildStatusBar(),
          
          // Action buttons at bottom
          _buildBottomActionCard(),
          
          // Recenter map button
          Positioned(
            right: 16,
            bottom: 140,
            child: FloatingActionButton(
              heroTag: 'recenterMap',
              backgroundColor: Colors.white,
              mini: true,
              onPressed: () {
                if (_driverLocation != null) {
                  _mapController.animateCamera(CameraUpdate.newLatLng(_driverLocation!));
                }
              },
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    return Positioned(
      top: 40,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlphaValue(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getStatusColor().withAlphaValue(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getStatusIcon(),
                color: _getStatusColor(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _rideState.statusText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'ETA: $_eta',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _mapController.animateCamera(
                          _rideState.currentStatus == RideStatus.inProgress
                              ? CameraUpdate.newLatLng(_dropoffLocation!)
                              : CameraUpdate.newLatLng(_pickupLocation!),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlphaValue(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_searching,
                          color: Colors.blue,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _callRider,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlphaValue(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.phone,
                          color: Colors.green,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (_rideState.currentStatus != RideStatus.idle) ...[
              const SizedBox(height: 12),
              Text(
                _getCurrentDestinationText(),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white60,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getCurrentDestinationText() {
    if (_rideState.currentStatus == RideStatus.heading || _rideState.currentStatus == RideStatus.arrived) {
      return 'Pickup location';
    } else {
      return 'Destination';
    }
  }

  Widget _buildBottomActionCard() {
    return Positioned(
      bottom: 40,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black87, Colors.grey.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlphaValue(0.5),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _openNavigation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.navigation, size: 20),
                        SizedBox(width: 8),
                        Text('Navigate', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    switch (_rideState.currentStatus) {
      case RideStatus.heading:
        return ElevatedButton(
          onPressed: _handleArrivedAtPickup,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'ARRIVED AT PICKUP',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        );
      
      case RideStatus.arrived:
        return ElevatedButton(
          onPressed: _handleStartTrip,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'START TRIP',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        );
      
      case RideStatus.inProgress:
        return ElevatedButton(
          onPressed: _handleCompleteRide,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'COMPLETE RIDE',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        );
      
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCompletionDialog() {
    final fare = _rideState.getEstimatedFare();
    final duration = _rideState.getTripDuration();
    
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade800, Colors.green.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlphaValue(0.5),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 48,
              ),
              const SizedBox(height: 16),
              const Text(
                'Ride Completed!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withAlphaValue(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Trip Duration:',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '${duration.inMinutes} min',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Fare Earned:',
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          '\$${fare.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Return to dashboard
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'BACK TO DASHBOARD',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (_rideState.currentStatus) {
      case RideStatus.heading:
        return Colors.blue;
      case RideStatus.arrived:
        return Colors.orange;
      case RideStatus.inProgress:
        return Colors.green;
      case RideStatus.completed:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (_rideState.currentStatus) {
      case RideStatus.heading:
        return Icons.directions_car;
      case RideStatus.arrived:
        return Icons.location_on;
      case RideStatus.inProgress:
        return Icons.local_taxi;
      case RideStatus.completed:
        return Icons.check_circle;
      default:
        return Icons.radio_button_off;
    }
  }
}
