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
    _initializeRide();
    _setupLocationTracking();
    _startEtaUpdates();
  }

  void _initializeRide() {
    // Parse pickup and dropoff coordinates
    _pickupLocation = LatLng(
      widget.rideData['lat'] ?? 0.0,
      widget.rideData['lng'] ?? 0.0,
    );
    
    // Mock dropoff location (in real app, get from geocoding)
    _dropoffLocation = const LatLng(25.2048, 55.2708); // Dubai example
    
    // Start the ride
    _rideState.startRide(widget.rideData);
  }

  void _setupLocationTracking() async {
    final locData = await location.getLocation();
    _driverLocation = LatLng(locData.latitude!, locData.longitude!);
    _updateMarkers();

    _locationSub = location.onLocationChanged.listen((newLoc) {
      setState(() {
        _driverLocation = LatLng(newLoc.latitude!, newLoc.longitude!);
        _updateMarkers();
        _updatePolyline();
      });
    });
  }

  void _startEtaUpdates() {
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
    } else if (_rideState.currentStatus == RideStatus.inProgress) {
      setState(() {
        _eta = '${(15 + (DateTime.now().millisecond % 20))} min';
      });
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
    if (_pickupLocation != null && _rideState.currentStatus == RideStatus.heading) {
      _markers.add(Marker(
        markerId: const MarkerId('pickup'),
        position: _pickupLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Pickup Location'),
      ));
    }
    
    // Dropoff marker
    if (_dropoffLocation != null && _rideState.currentStatus == RideStatus.inProgress) {
      _markers.add(Marker(
        markerId: const MarkerId('dropoff'),
        position: _dropoffLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Destination'),
      ));
    }
  }

  void _updatePolyline() {
    _polylines.clear();
    
    if (_driverLocation == null) return;
    
    LatLng? destination;
    if (_rideState.currentStatus == RideStatus.heading && _pickupLocation != null) {
      destination = _pickupLocation;
    } else if (_rideState.currentStatus == RideStatus.inProgress && _dropoffLocation != null) {
      destination = _dropoffLocation;
    }
    
    if (destination != null) {
      _polylines.add(Polyline(
        polylineId: const PolylineId('route'),
        points: [_driverLocation!, destination],
        color: Colors.blue,
        width: 4,
      ));
    }
  }

  void _handleArrivedAtPickup() {
    HapticFeedback.mediumImpact();
    _rideState.arrivedAtPickup();
    _updateMarkers();
    _updatePolyline();
  }

  void _handleStartTrip() {
    HapticFeedback.mediumImpact();
    _rideState.startTrip();
    _updateMarkers();
    _updatePolyline();
  }

  void _handleCompleteRide() {
    HapticFeedback.mediumImpact();
    _rideState.completeRide(fare: _rideState.getEstimatedFare());
    
    // Show completion dialog
    _showRideCompletedDialog();
  }

  void _showRideCompletedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildCompletionDialog(),
    );
  }

  void _openNavigation() async {
    LatLng? destination = _rideState.currentStatus == RideStatus.heading 
        ? _pickupLocation 
        : _dropoffLocation;
        
    if (destination != null) {
      final url = 'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
    }
  }

  void _callRider() async {
    // Mock phone number - in real app, get from rider data
    const phoneNumber = 'tel:+1234567890';
    if (await canLaunchUrl(Uri.parse(phoneNumber))) {
      await launchUrl(Uri.parse(phoneNumber));
    }
  }

  void _messageRider() {
    showDialog(
      context: context,
      builder: (context) => _buildMessageDialog(),
    );
  }

  Widget _buildMessageDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.all(16),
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
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Quick Messages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ...['I\'m on my way!', 'Arriving in 2 minutes', 'I\'m here - outside', 'Traffic delay - 5 min late', 'Please come to pickup point'].map(
              (message) => GestureDetector(
                onTap: () {
                  _sendQuickMessage(message);
                  Navigator.pop(context);
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlphaValue(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ).toList(),
          ],
        ),
      ),
    );
  }

  void _sendQuickMessage(String message) {
    // In real app, send message via socket or API
    print('📱 Sending message to rider: $message');
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Message sent: $message'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _etaTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _driverLocation ?? const LatLng(0, 0),
              zoom: 15,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
          
          // Top info card
          _buildTopInfoCard(),
          
          // Bottom action card
          _buildBottomActionCard(),
        ],
      ),
    );
  }

  Widget _buildTopInfoCard() {
    return Positioned(
      top: 50,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black87, Colors.grey.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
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
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getStatusColor().withAlphaValue(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getStatusIcon(),
                    color: _getStatusColor(),
                    size: 20,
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'ETA: $_eta',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                // Enhanced Communication Buttons
                Row(
                  children: [
                    GestureDetector(
                      onTap: _messageRider,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withAlphaValue(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.message,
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

  String _getCurrentDestinationText() {
    switch (_rideState.currentStatus) {
      case RideStatus.heading:
        return widget.rideData['pickupLocation'] ?? 'Pickup location';
      case RideStatus.arrived:
        return 'Waiting for rider...';
      case RideStatus.inProgress:
        return widget.rideData['dropoffLocation'] ?? 'Destination';
      default:
        return '';
    }
  }
}
