// lib/services/ride_firebase_adapter.dart
import 'dart:async';
import '../utils/app_logger_fixed.dart';
import 'firebase_service.dart';

/// Adapter class that provides the same interface as the original RideSocketService
/// but uses Firebase Realtime Database under the hood
class RideFirebaseAdapter {
  final FirebaseService _firebaseService = FirebaseService();
  
  // Driver specific callbacks
  Function(Map<String, dynamic>)? onRideRequest;
  Function(String)? onRideCancelled;
  
  // Rider specific callbacks
  Function(Map<String, dynamic>)? onRideAccepted;
  Function(Map<String, dynamic>)? onDriverArrived;
  
  String? _userId;
  String? _userType; // 'driver' or 'rider'
  bool _isConnected = false;
  StreamSubscription? _driverRideRequestsSubscription;
  StreamSubscription? _rideStatusSubscription;
  String? _currentRideId;
  
  // Getters
  bool get isConnected => _isConnected;
  String? get userId => _userId;
  String? get userType => _userType;
  
  // DRIVER METHODS
  
  /// Connect as a driver
  Future<void> connectAsDriver(String driverId) async {
    try {
      AppLogger.enter('connectAsDriver', tag: 'RideFirebaseAdapter');
      AppLogger.info('Connecting as driver: $driverId', tag: 'RideFirebaseAdapter');
      
      _userId = driverId;
      _userType = 'driver';
      
      // Start listening for ride requests
      _listenForRideRequests();
      
      _isConnected = true;
      AppLogger.info('Driver connected successfully: $driverId', tag: 'RideFirebaseAdapter');
      AppLogger.exit('connectAsDriver', tag: 'RideFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Driver connection error', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Listen for incoming ride requests
  void _listenForRideRequests() {
    // Cancel previous subscription if exists
    _driverRideRequestsSubscription?.cancel();
    
    // Get driver's current location - in a real app, you'd get this from a location service
    // For now, we'll use hardcoded values for demonstration
    const double driverLat = 37.7749; // Example: San Francisco
    const double driverLng = -122.4194;
    
    // Listen for ride requests using Firebase
    _driverRideRequestsSubscription = _firebaseService
      .getAvailableRideRequests(
        driverLat: driverLat,
        driverLng: driverLng,
        maxDistanceInKm: 10,  // 10km radius
        carType: 'economy',  // Replace with actual car type
      )
      .listen((requests) {
        for (final request in requests) {
          // Notify about new ride request
          if (onRideRequest != null) {
            AppLogger.info('New ride request received: ${request['id']}', 
              tag: 'RideFirebaseAdapter');
            onRideRequest!(request);
          }
        }
      }, onError: (error) {
        AppLogger.error('Error listening for ride requests', 
          tag: 'RideFirebaseAdapter', 
          error: error);
      });
  }
  
  /// Update driver location
  Future<void> updateDriverLocation({
    required double latitude,
    required double longitude,
    required bool isOnline,
  }) async {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot update location: Not connected as driver', 
        tag: 'RideFirebaseAdapter');
      return;
    }
    
    try {
      await _firebaseService.updateDriverLocation(
        driverId: _userId!,
        latitude: latitude,
        longitude: longitude,
        isOnline: isOnline,
      );
      
      AppLogger.debug('Driver location updated: $latitude, $longitude', 
        tag: 'RideFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Error updating driver location', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
    }
  }
  
  /// Accept a ride request
  Future<void> acceptRideRequest({
    required String rideId,
    required Map<String, dynamic> driverLocation,
  }) async {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot accept ride: Not connected as driver', 
        tag: 'RideFirebaseAdapter');
      return;
    }
    
    try {
      AppLogger.enter('acceptRideRequest', tag: 'RideFirebaseAdapter');
      AppLogger.info('Driver $_userId accepting ride $rideId', tag: 'RideFirebaseAdapter');
      
      await _firebaseService.acceptRideRequest(
        rideId: rideId,
        driverId: _userId!,
        driverLocation: driverLocation,
        driverName: 'Driver Name', // Replace with actual driver name
        vehicleInfo: 'Toyota Camry', // Replace with actual vehicle info
      );
      
      // Store the current ride ID
      _currentRideId = rideId;
      
      // Listen for ride status updates
      _listenForRideStatusUpdates(rideId);
      
      AppLogger.info('Ride request accepted successfully', tag: 'RideFirebaseAdapter');
      AppLogger.exit('acceptRideRequest', tag: 'RideFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to accept ride request', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  // RIDER METHODS
  
  /// Connect as a rider
  Future<void> connectAsRider(String riderId) async {
    try {
      AppLogger.enter('connectAsRider', tag: 'RideFirebaseAdapter');
      AppLogger.info('Connecting as rider: $riderId', tag: 'RideFirebaseAdapter');
      
      _userId = riderId;
      _userType = 'rider';
      _isConnected = true;
      
      AppLogger.info('Rider connected successfully: $riderId', tag: 'RideFirebaseAdapter');
      AppLogger.exit('connectAsRider', tag: 'RideFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Rider connection error', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Create a new ride request
  Future<String> requestRide({
    required Map<String, dynamic> pickupLocation,
    required Map<String, dynamic> dropoffLocation,
    required String carType,
    String? paymentMethod,
    double? estimatedFare,
  }) async {
    if (_userId == null || _userType != 'rider') {
      AppLogger.warning('Cannot request ride: Not connected as rider', 
        tag: 'RideFirebaseAdapter');
      throw Exception('Not connected as rider');
    }
    
    try {
      AppLogger.enter('requestRide', tag: 'RideFirebaseAdapter');
      AppLogger.info('Rider $_userId requesting ride', tag: 'RideFirebaseAdapter');
      
      final rideId = await _firebaseService.createRideRequest(
        riderId: _userId!,
        pickupLocation: pickupLocation,
        dropoffLocation: dropoffLocation,
        carType: carType,
        paymentMethod: paymentMethod,
        estimatedFare: estimatedFare,
      );
      
      // Store the current ride ID
      _currentRideId = rideId;
      
      // Listen for ride status updates
      _listenForRideStatusUpdates(rideId);
      
      AppLogger.info('Ride request created: $rideId', tag: 'RideFirebaseAdapter');
      AppLogger.exit('requestRide', tag: 'RideFirebaseAdapter');
      return rideId;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to request ride', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Cancel a ride request
  Future<void> cancelRideRequest(String rideId) async {
    if (_userId == null || _userType != 'rider') {
      AppLogger.warning('Cannot cancel ride: Not connected as rider', 
        tag: 'RideFirebaseAdapter');
      return;
    }
    
    try {
      AppLogger.enter('cancelRideRequest', tag: 'RideFirebaseAdapter');
      AppLogger.info('Rider $_userId cancelling ride $rideId', tag: 'RideFirebaseAdapter');
      
      await _firebaseService.updateRideStatus(
        rideId: rideId,
        status: 'cancelled',
        additionalData: {
          'cancelledBy': 'rider',
          'cancelledAt': DateTime.now().toIso8601String(),
        },
      );
      
      // Clear current ride ID
      if (_currentRideId == rideId) {
        _currentRideId = null;
        _rideStatusSubscription?.cancel();
      }
      
      AppLogger.info('Ride request cancelled successfully', tag: 'RideFirebaseAdapter');
      AppLogger.exit('cancelRideRequest', tag: 'RideFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to cancel ride request', 
        tag: 'RideFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  // COMMON METHODS
  
  /// Listen for updates to a ride's status
  void _listenForRideStatusUpdates(String rideId) {
    // Cancel previous subscription if exists
    _rideStatusSubscription?.cancel();
    
    // Listen for ride status updates
    _rideStatusSubscription = _firebaseService
      .getCurrentRideStatus(rideId)
      .listen((rideData) {
        if (rideData == null) return;
        
        final status = rideData['status'] as String?;
        
        if (_userType == 'rider') {
          // Handle events for rider
          if (status == 'accepted' && onRideAccepted != null) {
            onRideAccepted!(rideData);
          } else if (status == 'arrived' && onDriverArrived != null) {
            onDriverArrived!(rideData);
          }
        } else if (_userType == 'driver') {
          // Handle events for driver
          if (status == 'cancelled' && onRideCancelled != null) {
            onRideCancelled!(rideId);
          }
        }
      }, onError: (error) {
        AppLogger.error('Error listening for ride status', 
          tag: 'RideFirebaseAdapter', 
          error: error);
      });
  }
  
  /// Disconnect and clean up
  void disconnect() {
    AppLogger.enter('disconnect', tag: 'RideFirebaseAdapter');
    
    _driverRideRequestsSubscription?.cancel();
    _rideStatusSubscription?.cancel();
    
    _isConnected = false;
    _currentRideId = null;
    
    AppLogger.info('Disconnected ${_userType ?? "unknown"}: ${_userId ?? "unknown"}', 
      tag: 'RideFirebaseAdapter');
    AppLogger.exit('disconnect', tag: 'RideFirebaseAdapter');
  }
}
