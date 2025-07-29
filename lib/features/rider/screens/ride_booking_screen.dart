import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
// import 'package:latlong2/latlong.dart' as latlong; // Not needed after manual bearing calculation
// No need to import ride_socket_service.dart as we're importing it via main_rider.dart
import '../../../../main_rider.dart' show rideSocketService;
import '../../../features/auth/services/auth_service.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../utils/car_icon_provider.dart';
import '../../../utils/color_extensions.dart';
import 'live_tracking_screen.dart' show LiveTrackingScreen;
import '../../../models/vehicle_type.dart';

class RideBookingScreen extends StatefulWidget {
  const RideBookingScreen({super.key});

  @override
  State<RideBookingScreen> createState() => _RideBookingScreenState();
}

class _RideBookingScreenState extends State<RideBookingScreen> {
  // Map controller and state
  late GoogleMapController _mapController;
  LatLng _initialPosition = const LatLng(25.2048, 55.2708);
  LatLng? _dropoffPosition;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};
  
  // Car animation
  BitmapDescriptor? _carIcon;
  Marker? _carMarker;
  Timer? _carAnimationTimer;
  final List<LatLng> _routePoints = [];
  int _currentCarIndex = 0;
  
  // Map styling
  String _mapStyle = '';
  final bool _darkMapEnabled = true;

  // UI controllers
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();
  
  // State flags
  bool isLoading = false;
  bool _mapControllerReady = false;
  bool _waitingForDriver = false;
  String _connectionStatus = 'Disconnected';
  
  // Fare calculation
  Map<String, dynamic>? _fareEstimate;
  
  // Vehicle selection
  VehicleType _selectedVehicleType = VehicleTypes.getAll()[0]; // Default to economy
  
  // Payment method
  String _selectedPaymentMethod = 'Cash on Delivery';
  final List<String> _paymentMethods = [
    'Cash on Delivery',
    'Zain Cash',
    'Credit Card'
  ];

  @override
  void initState() {
    super.initState();
    _loadMapStyle();
    _determinePosition();
    _loadCarIcon();
    
    // Initialize connection state based on current socket status
    _connectionStatus = rideSocketService.isConnected ? 'Connected' : 'Disconnected';
    
    // Setup callbacks and connect to socket server
    _setupSocketCallbacks();
    
    // Add a small delay to ensure UI is ready before attempting connection
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _connectToSocketServer(); // Connect to socket server
      }
    });
  }

  Future<void> _loadMapStyle() async {
    try {
      String style = await rootBundle.loadString('assets/map_styles/dark_map_style.json');
      setState(() {
        _mapStyle = style;
      });
    } catch (e) {
      debugPrint('Error loading map style: $e');
    }
  }

  void _setupSocketCallbacks() {
    // Setup error handling callbacks
    rideSocketService.onError = (error) {
      if (mounted) {
        debugPrint('🛑 Socket error: $error');
        
        // Don't show dialog for common connection issues
        if (error.contains('timeout') || error.contains('reconnect')) {
          // Just show a snackbar instead of a modal dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connection issue: $error'),
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () {
                  // Attempt to reconnect
                  _connectToSocketServer();
                },
              ),
            ),
          );
        } else {
          // Show dialog for critical errors
          _showErrorDialog('Connection Error', error);
        }
      }
    };

    // Set connection status callback
    rideSocketService.onConnectionStatusChanged = (status) {
      if (mounted) {
        debugPrint('📶 Connection status: $status');
        AppLogger.info('Socket connection status changed to: $status', tag: 'RideBookingScreen');
        
        setState(() {
          // Update connection status in UI
          _connectionStatus = status;
        });
        
        // Show a toast for connection status changes
        if (status.contains('connected') || status.contains('Connected')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$status to server'),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
        } else if (status.contains('reconnecting') || status.contains('Reconnecting')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(status),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    };

    // Setup socket callback via the rideSocketService instead of direct socket access
    // This prevents issues with late initialization
    rideSocketService.onRideAccepted = (data) {
      if (mounted) {
        setState(() {
          _waitingForDriver = false;
        });
        _navigateToLiveTracking(data);
      }
    };
  }

  void _navigateToLiveTracking(Map<String, dynamic> rideData) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LiveTrackingScreen(rideData: rideData),
      ),
    );
  }

  Future<void> _loadCarIcon() async {
    try {
      // Extract the car type from the icon path (e.g., "economy" from "assets/icons/economy_car.png")
      final String carType = _selectedVehicleType.type;
      
      AppLogger.info('Loading car icon for type: $carType', tag: 'RideBookingScreen');
      
      // Use the CarIconProvider to get the icon
      final carIcon = await CarIconProvider().getCarIcon(carType);
      
      if (mounted) {
        setState(() {
          _carIcon = carIcon;
          AppLogger.info('Car icon loaded successfully for $carType', tag: 'RideBookingScreen');
        });
      }
    } catch (e) {
      AppLogger.error('Failed to load car icon: $e', tag: 'RideBookingScreen');
      
      // Final fallback - use default marker if all attempts fail
      if (mounted) {
        setState(() {
          _carIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
          AppLogger.warning('Using default marker as fallback', tag: 'RideBookingScreen');
        });
        
        // Show a warning that we're using a different icon
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Using default marker: ${_selectedVehicleType.name}'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        });
        
        debugPrint('⚠️ Using default marker as last resort');
      }
    }
  }
  
  // Removed _getBytesFromAsset method as we now use the CarIconProvider

  Future<void> _determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showErrorDialog('Location Services Disabled', 
          'Please enable location services to use this app.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showErrorDialog('Location Permission Denied', 
            'Location permission is required to book rides.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showErrorDialog('Location Permission Required', 
          'Please enable location permission in your device settings to use this app.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      
      final newPosition = LatLng(position.latitude, position.longitude);
      
      setState(() {
        _initialPosition = newPosition;
      });

      // Update map camera to current location if controller is ready
      if (_mapControllerReady && mounted) {
        _mapController.animateCamera(
          CameraUpdate.newLatLng(newPosition),
        );
      }

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude, 
          position.longitude
        );
        if (placemarks.isNotEmpty && mounted) {
          final place = placemarks.first;
          setState(() {
            _pickupController.text = '${place.street ?? ''}, ${place.locality ?? ''}';
          });
        }
      } catch (e) {
        debugPrint('⚠️ Could not get address from coordinates: $e');
        // Don't show error to user for this, it's not critical
      }
    } catch (e) {
      debugPrint('❌ Location error: $e');
      if (mounted) {
        _showErrorDialog('Location Error', 
          'Could not get your current location. Please check your GPS and internet connection.');
      }
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapControllerReady = true;
    
    // Style is now applied directly in the GoogleMap widget via the style parameter
    // Show a toast if map style loading failed
    if (_darkMapEnabled && _mapStyle.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error loading map style. Using default style.'),
              duration: Duration(seconds: 3),
            ),
          );
        }
      });
    }
    
    // If we already have a position, move camera to it
    if (_initialPosition.latitude != 25.2048 || _initialPosition.longitude != 55.2708) {
      _mapController.animateCamera(
        CameraUpdate.newLatLng(_initialPosition),
      );
    }
  }

  void _confirmBooking() async {
    final pickup = _pickupController.text.trim();
    final dropoff = _dropoffController.text.trim();
    
    // Input validation
    if (pickup.isEmpty || dropoff.isEmpty) {
      _showErrorDialog('Missing Information', 'Please fill in both pickup and drop-off locations');
      return;
    }

    if (_dropoffPosition == null) {
      _showErrorDialog('Invalid Location', 'Please select a valid drop-off location from the suggestions');
      return;
    }

    // Check network connection
    if (!rideSocketService.isConnected) {
      _showErrorDialog(
        'Connection Error', 
        'No connection to the server. Would you like to try reconnecting?',
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _connectToSocketServer();
              _showSnackBar('Attempting to reconnect...');
            },
            child: const Text('Reconnect'),
          ),
        ],
      );
      return;
    }

    setState(() {
      isLoading = true;
      _waitingForDriver = false;
    });

    try {
      // Calculate fare estimate with error handling
      await _calculateFareEstimate();
      
      final payload = {
        'rideId': 'ride-${DateTime.now().millisecondsSinceEpoch}',
        'pickupLocation': pickup,
        'dropoffLocation': dropoff,
        'lat': _initialPosition.latitude,
        'lng': _initialPosition.longitude,
        'dropoffLat': _dropoffPosition?.latitude,
        'dropoffLng': _dropoffPosition?.longitude,
        'riderId': '550e8400-e29b-41d4-a716-446655440001', // This should come from auth service
        'riderName': 'Test Rider', // Add rider name for the driver to see
        'vehicleType': _selectedVehicleType.id,
        'paymentMethod': _selectedPaymentMethod,
        'estimatedFare': _fareEstimate != null ? _fareEstimate!['fare'] : '0.00',
        'timestamp': DateTime.now().toIso8601String(),
      };

      // Add timeout and error handling
      await Future.delayed(const Duration(seconds: 1));
      
      try {
        // Double-check connection before sending
        if (!rideSocketService.isConnected) {
          AppLogger.error('Socket not connected when trying to request ride', tag: 'RideBooking');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connection issue! Trying to reconnect...'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            )
          );
          
          // Try to reconnect
          final authService = AuthService();
          final userId = await authService.getUserId();
          if (userId != null) {
            rideSocketService.connect(
              userId: userId,
              userType: 'rider',
            );
            
            // Wait for connection to establish
            await Future.delayed(Duration(seconds: 2));
            
            if (!rideSocketService.isConnected) {
              throw Exception('Could not reconnect. Please check your internet connection.');
            }
          } else {
            throw Exception('User ID not available. Please log in again.');
          }
        }
        
        AppLogger.info('Sending ride request with payload: ${jsonEncode(payload)}', tag: 'RideBooking');
        
        // Send the request using the unified ride socket service with named parameters
        final success = await rideSocketService.requestRide(
          pickupLat: payload['lat'],
          pickupLng: payload['lng'],
          destinationLat: payload['dropoffLat'] ?? 0.0,
          destinationLng: payload['dropoffLng'] ?? 0.0,
          pickupAddress: payload['pickupLocation'] ?? 'Unknown pickup',
          destinationAddress: payload['dropoffLocation'] ?? 'Unknown destination',
          vehicleType: payload['vehicleType'] ?? 'economy',
        );
        
        AppLogger.info('Ride request sent successfully: $success', tag: 'RideBooking');
        
        // Calculate the route (visual feedback)
        await _calculateRoute(dropoff);

        setState(() {
          isLoading = false;
          _waitingForDriver = true;
        });

        // Show searching dialog with timeout
        _showSearchingDialog();
        
        // Set a timeout for driver search
        Timer(const Duration(seconds: 45), () {
          if (_waitingForDriver && mounted) {
            Navigator.pop(context); // Close dialog
            setState(() {
              _waitingForDriver = false;
            });
            _showErrorDialog(
              'No Drivers Found', 
              'We couldn\'t find any drivers nearby at this time. Please try again later.',
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            );
          }
        });
      } catch (e) {
        setState(() {
          isLoading = false;
        });
        _showErrorDialog(
          'Booking Failed', 
          'Failed to send ride request: ${e.toString()}. Please try again.'
        );
        debugPrint('❌ Ride booking error: $e');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorDialog('Calculation Error', 'Failed to calculate route. Please check your locations and try again.');
      debugPrint('❌ Route calculation error: $e');
    }
  }

  Future<void> _calculateFareEstimate() async {
    if (_dropoffPosition == null) return;

    final distanceInKm = _calculateDistance(
      _initialPosition.latitude,
      _initialPosition.longitude,
      _dropoffPosition!.latitude,
      _dropoffPosition!.longitude,
    );

    final baseFare = _selectedVehicleType.basePrice; // Base fare from vehicle type
    final perKmRate = _selectedVehicleType.pricePerKm; // Rate per km from vehicle type
    final estimatedFare = baseFare + (distanceInKm * perKmRate);
    
    // Calculate time based on vehicle type (premium vehicles might be faster)
    double avgSpeed = 40.0; // Default speed in km/h
    if (_selectedVehicleType.id == 'premium') {
      avgSpeed = 45.0;
    } else if (_selectedVehicleType.id == 'comfort') {
      avgSpeed = 42.0;
    }
    final estimatedTime = (distanceInKm / avgSpeed) * 60; // Convert to minutes

    setState(() {
      _fareEstimate = {
        'distance': distanceInKm.toStringAsFixed(1),
        'fare': (estimatedFare / 1000).toStringAsFixed(2), // Convert to appropriate currency unit
        'time': estimatedTime.toStringAsFixed(0),
        'vehicleType': _selectedVehicleType.id,
      };
    });
  }

  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000; // Convert to km
  }

  void _showSearchingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              const Text(
                'Finding nearby drivers...',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Please wait while we connect you with a driver',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _cancelRideRequest,
                child: const Text('Cancel Request', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _cancelRideRequest() {
    setState(() {
      _waitingForDriver = false;
    });
    Navigator.pop(context); // Close dialog
    _showSnackBar('Ride request cancelled');
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showErrorDialog(
    String title, 
    String message, 
    {List<Widget>? actions}
  ) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 10),
              Flexible(child: Text(title, style: const TextStyle(color: Colors.red))),
            ],
          ),
          content: Text(message),
          actions: actions ?? [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _calculateRoute(String dropoffAddress) async {
    debugPrint('📍 dropoffAddress received: $dropoffAddress');

    try {
      List<Location> locations = await locationFromAddress(dropoffAddress);
      
      if (locations.isEmpty) {
        throw Exception('No location found for the provided address');
      }

      debugPrint('✅ Geocoded dropoff location: ${locations[0].latitude}, ${locations[0].longitude}');
      final LatLng dropoffLocation = LatLng(locations[0].latitude, locations[0].longitude);
      setState(() {
        _dropoffPosition = dropoffLocation;
      });

      // Create a custom polyline solution
      final origin = '${_initialPosition.latitude},${_initialPosition.longitude}';
      final destination = '${_dropoffPosition!.latitude},${_dropoffPosition!.longitude}';
      
      // Manually fetch the directions API
      final directionsUrl = 'https://maps.googleapis.com/maps/api/directions/json'
          '?origin=$origin'
          '&destination=$destination'
          '&key=AIzaSyCiq5y0Zwqa6qG83h05YIZ4qarCUC_DPqg';
      
      final directionsResponse = await http.get(Uri.parse(directionsUrl));
      final directionsData = json.decode(directionsResponse.body);
      
      if (directionsData['status'] != 'OK') {
        throw Exception('Failed to get directions: ${directionsData['status']}');
      }
      
      // Extract the polyline points
      final points = PolylinePoints().decodePolyline(
        directionsData['routes'][0]['overview_polyline']['points']
      );

      setState(() {
        _routePoints.clear();
        _routePoints.addAll(points.map((p) => LatLng(p.latitude, p.longitude)).toList());

        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.blue,
            width: 5,
            points: _routePoints,
          ),
        );

        _markers.clear();
        _markers.addAll({
          Marker(
            markerId: const MarkerId('pickup'),
            position: _initialPosition,
            infoWindow: const InfoWindow(title: 'Pickup'),
          ),
          Marker(
            markerId: const MarkerId('dropoff'),
            position: _dropoffPosition!,
            infoWindow: const InfoWindow(title: 'Drop-off'),
          ),
        });
      });

      // Fit the route on screen
      if (_mapControllerReady && mounted) {
        final bounds = LatLngBounds(
          southwest: LatLng(
            math.min(_initialPosition.latitude, _dropoffPosition!.latitude),
            math.min(_initialPosition.longitude, _dropoffPosition!.longitude),
          ),
          northeast: LatLng(
            math.max(_initialPosition.latitude, _dropoffPosition!.latitude),
            math.max(_initialPosition.longitude, _dropoffPosition!.longitude),
          ),
        );
        
        _mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
      }

      _animateCar();

    } catch (e) {
      debugPrint('❌ Geocoding failed in _calculateRoute(): $e');
      _showSnackBar('Invalid drop-off location. Try a different place.');
    }
  }

  void _animateCar() {
    _carAnimationTimer?.cancel();
    _currentCarIndex = 0;

    if (_routePoints.isEmpty || _carIcon == null) return;

    _carAnimationTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_currentCarIndex >= _routePoints.length) {
        timer.cancel();
        return;
      }

      final position = _routePoints[_currentCarIndex];
      
      // Calculate bearing for car rotation if there's a next point
      double bearing = 0.0;
      if (_currentCarIndex < _routePoints.length - 1) {
        final nextPosition = _routePoints[_currentCarIndex + 1];
        bearing = _calculateBearing(position, nextPosition);
      }
      
      setState(() {
        // Remove previous car marker if it exists
        _markers.removeWhere((m) => m.markerId.value == 'car');
        
        // Add new car marker with updated position and rotation
        _carMarker = Marker(
          markerId: const MarkerId('car'),
          position: position,
          icon: _carIcon!,
          anchor: const Offset(0.5, 0.5),
          rotation: bearing,
          flat: true,
        );
        
        _markers.add(_carMarker!);
      });

      _currentCarIndex++;
    });
  }
  
  // Calculate bearing between two points for car rotation
  double _calculateBearing(LatLng start, LatLng end) {
    // Manual bearing calculation using coordinates
    final double startLat = start.latitude * (math.pi / 180.0);
    final double startLng = start.longitude * (math.pi / 180.0);
    final double endLat = end.latitude * (math.pi / 180.0);
    final double endLng = end.longitude * (math.pi / 180.0);
    
    final double dLng = endLng - startLng;
    
    final double y = math.sin(dLng) * math.cos(endLat);
    final double x = math.cos(startLat) * math.sin(endLat) -
        math.sin(startLat) * math.cos(endLat) * math.cos(dLng);
    
    double bearing = math.atan2(y, x);
    bearing = bearing * (180.0 / math.pi);
    bearing = (bearing + 360.0) % 360.0;
    
    return bearing;
  }

  void _handleDropoffAutocomplete() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildPlacesSearch(),
    );

    if (result != null) {
      debugPrint("🧭 Dropoff value changed: $result");
      _dropoffController.text = result;
      _calculateRoute(result);
    }
  }

  Widget _buildPlacesSearch() {
    final searchController = TextEditingController();
    final places = ValueNotifier<List<Map<String, dynamic>>>([]);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            autofocus: true,
            style: const TextStyle(color: Colors.black),
            decoration: const InputDecoration(
              hintText: 'Search for a place...',
              hintStyle: TextStyle(color: Colors.grey),
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => _searchPlaces(value, places),
            onSubmitted: (value) {
              debugPrint("📍 Dropoff submitted: $value");
              if (value.isNotEmpty) {
                Navigator.pop(context, value);
              }
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: places,
              builder: (context, placesList, _) {
                return ListView.builder(
                  itemCount: placesList.length,
                  itemBuilder: (context, index) {
                    final place = placesList[index];
                    return ListTile(
                      leading: const Icon(Icons.location_on, color: Colors.grey),
                      title: Text(
                        place['description'] ?? '',
                        style: const TextStyle(color: Colors.black),
                      ),
                      onTap: () {
                        debugPrint("📍 Place selected: ${place['description']}");
                        Navigator.pop(context, place['description']);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _searchPlaces(String input, ValueNotifier<List<Map<String, dynamic>>> places) async {
    if (input.isEmpty) {
      places.value = [];
      return;
    }

    try {
      final url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json'
          '?input=${Uri.encodeComponent(input)}'
          '&key=AIzaSyCiq5y0Zwqa6qG83h05YIZ4qarCUC_DPqg'
          '&components=country:iq';
      
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        places.value = List<Map<String, dynamic>>.from(data['predictions'] ?? []);
      }
    } catch (e) {
      debugPrint('Places search error: $e');
    }
  }

  void _showVehicleTypeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Vehicle Type',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: Colors.black
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: VehicleTypes.getAll().length,
                itemBuilder: (context, index) {
                  final vehicleType = VehicleTypes.getAll()[index];
                  final isSelected = vehicleType.id == _selectedVehicleType.id;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedVehicleType = vehicleType;
                      });
                      _loadCarIcon();
                      _calculateFareEstimate();
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            vehicleType.iconPath,
                            height: 40,
                            errorBuilder: (context, error, stackTrace) => 
                              Icon(Icons.directions_car, 
                                size: 40, 
                                color: isSelected ? Colors.white : Colors.black
                              ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            vehicleType.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            '${(vehicleType.basePrice / 1000).toStringAsFixed(1)}K IQD',
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white70 : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Zain Cash':
        return Icons.account_balance_wallet;
      case 'Credit Card':
        return Icons.credit_card;
      case 'Cash on Delivery':
      default:
        return Icons.money;
    }
  }

  @override
  void dispose() {
    // Cancel timers
    _carAnimationTimer?.cancel();
    
    // Clean up controllers
    if (_mapControllerReady) {
      _mapController.dispose();
    }
    _pickupController.dispose();
    _dropoffController.dispose();
    
    // Other cleanup
    _polylines.clear();
    _markers.clear();
    _routePoints.clear();
    
    // Socket cleanup - don't disconnect here as it's shared with other screens
    // rideSocketService.disconnect();
    
    super.dispose();
  }

  void _connectToSocketServer() async {
    try {
      // Skip if already connected
      if (rideSocketService.isConnected) {
        AppLogger.info('Socket already connected, skipping reconnection', tag: 'RideBookingScreen');
        setState(() {
          _connectionStatus = 'Connected';
        });
        return;
      }
      
      // Get the actual rider ID from authentication service
      final authService = AuthService();
      final userId = await authService.getUserId();
      
      if (userId != null) {
        AppLogger.info('Connecting to socket server with userId: $userId', tag: 'RideBookingScreen');
        
        // Set connection status to connecting while we attempt connection
        setState(() {
          _connectionStatus = 'Connecting...';
        });
        
        // Note: Callbacks are already set up in _setupSocketCallbacks()
        // Just connect with the required parameters
        rideSocketService.connect(
          userId: userId,
          userType: 'rider'
        );
      } else {
        AppLogger.error('Failed to get user ID from auth service', tag: 'RideBookingScreen');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Authentication error. Please log in again.'),
              backgroundColor: Colors.red,
            )
          );
        }
      }
    } catch (e) {
      AppLogger.error('Error connecting to socket server: $e', tag: 'RideBookingScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection error: ${e.toString()}'),
            backgroundColor: Colors.red,
          )
        );
      }
    }
  }

  // Debug helper method to check socket connection status
  void _debugSocketConnection() {
    final isConnected = rideSocketService.isConnected;
    final socketInstance = rideSocketService.socket != null ? "available" : "null";
    final currentStatus = _connectionStatus;
    
    AppLogger.info(
      'Socket debug - Connected: $isConnected, Socket: $socketInstance, Status: $currentStatus',
      tag: 'RideBookingScreen'
    );
    
    // Show debug info to user
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Socket: $socketInstance, Connected: $isConnected, Status: $currentStatus'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Reconnect',
          onPressed: _connectToSocketServer,
        ),
      )
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
      );
    }
    
    if (_waitingForDriver) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Text('Waiting for driver...', style: TextStyle(fontSize: 16, color: Colors.white)),
        ],
      );
    }
    
    return const Text(
      'Confirm Booking',
      style: TextStyle(fontSize: 16, color: Colors.white),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.black), // Make text visible
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey), // Make hint visible
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black54),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black26),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _initialPosition,
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false, // Disable default button
            zoomControlsEnabled: false,
            polylines: _polylines,
            markers: _markers,
            padding: const EdgeInsets.only(top: 80, bottom: 200), // Add padding to move controls
            style: _darkMapEnabled && _mapStyle.isNotEmpty ? _mapStyle : null, // Use new style parameter
          ),
          // Connection status indicator
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _connectionStatus.contains('Connected') 
                    ? Colors.green.withOpacity(0.7)
                    : _connectionStatus.contains('Reconnecting')
                        ? Colors.orange.withOpacity(0.7)
                        : Colors.red.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _connectionStatus.contains('Connected')
                        ? Icons.wifi
                        : _connectionStatus.contains('Reconnecting')
                            ? Icons.sync
                            : Icons.wifi_off,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _connectionStatus,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Debug button
                        IconButton(
                          onPressed: _debugSocketConnection,
                          icon: const Icon(Icons.bug_report, color: Colors.white, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                          tooltip: 'Debug socket',
                        ),
                        const SizedBox(width: 4),
                        // Retry connection button
                        if (!_connectionStatus.contains('Connected'))
                          TextButton(
                            onPressed: _connectToSocketServer,
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: const Size(60, 24),
                            ),
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Add custom my location button
          Positioned(
            top: 60,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'recenterMapRider',
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () async {
                await _determinePosition();
                if (_mapControllerReady) {
                  _mapController.animateCamera(
                    CameraUpdate.newCameraPosition(
                      CameraPosition(
                        target: _initialPosition,
                        zoom: 16,
                      ),
                    ),
                  );
                }
              },
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),
          // Add vehicle type selector button
          Positioned(
            top: 60,
            left: 16,
            child: FloatingActionButton(
              heroTag: 'vehicleTypeSelector',
              mini: true,
              backgroundColor: Colors.white,
              onPressed: _showVehicleTypeSelector,
              child: Image.asset(
                _selectedVehicleType.iconPath,
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) => 
                  const Icon(Icons.directions_car, color: Colors.black),
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTextField(_pickupController, 'Pickup Location'),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _handleDropoffAutocomplete,
                    child: AbsorbPointer(
                      child: _buildTextField(_dropoffController, 'Drop-off Location'),
                    ),
                  ),
                  // Vehicle type info 
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _showVehicleTypeSelector,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black26),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            _selectedVehicleType.iconPath,
                            width: 24,
                            height: 24,
                            errorBuilder: (context, error, stackTrace) => 
                              const Icon(Icons.directions_car, color: Colors.black),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _selectedVehicleType.name,
                            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          Text(
                            '${_selectedVehicleType.maxPassengers} seats',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  // Payment Method Selector
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white, // Added white background
                      border: Border.all(color: Colors.black26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedPaymentMethod,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        style: const TextStyle(color: Colors.black, fontSize: 16),
                        dropdownColor: Colors.white, // Added white dropdown background
                        items: _paymentMethods.map((String method) {
                          return DropdownMenuItem<String>(
                            value: method,
                            child: Row(
                              children: [
                                Icon(
                                  _getPaymentIcon(method),
                                  color: Colors.grey[600], // Changed from orange to grey/silver
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  method,
                                  style: const TextStyle(color: Colors.black), // Explicit black text
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedPaymentMethod = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  // Fare estimate preview
                  if (_fareEstimate != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_fareEstimate!['distance']} km',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black
                                ),
                              ),
                              Text(
                                '~${_fareEstimate!['time']} min',
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                            ],
                          ),
                          Text(
                            '\$${_fareEstimate!['fare']}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (isLoading || _waitingForDriver) ? null : _confirmBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _buildButtonContent(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
