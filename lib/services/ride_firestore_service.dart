// lib/services/ride_firestore_service.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/app_logger_fixed.dart';

/// A service that handles ride requests and responses using Firebase Firestore
/// Replaces the WebSocket-based RideSocketService with a pure Firebase implementation
class RideFirestoreService {
  static final RideFirestoreService _instance = RideFirestoreService._internal();
  
  factory RideFirestoreService() {
    return _instance;
  }
  
  RideFirestoreService._internal();

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Subscription management
  final Map<String, StreamSubscription> _subscriptions = {};
  
  // Service state
  String? _userId;
  String? _userType; // 'driver' or 'rider'
  String? _currentRideId;
  bool _isInitialized = false;
  
  // Driver specific callbacks
  Function(Map<String, dynamic>)? onRideRequest;
  Function(String)? onRideCancelled;
  
  // Rider specific callbacks
  Function(Map<String, dynamic>)? onRideAccepted;
  Function(Map<String, dynamic>)? onDriverArrived;
  Function(Map<String, dynamic>)? onRideStarted;
  Function(Map<String, dynamic>)? onRideCompleted;
  
  // Common callbacks
  Function(String)? onError;
  Function(String)? onConnectionStatusChanged;
  Function(List<dynamic>)? onNearbyDriversReceived;
  
  // Service status
  bool get isConnected => _isInitialized && _userId != null;
  String? get userId => _userId;
  String? get userType => _userType;
  
  /// Initialize the service for the specified user role
  Future<bool> initialize({required String userId, required String userType}) async {
    try {
      AppLogger.enter('initialize', tag: 'RideFirestoreService');
      AppLogger.info('Initializing RideFirestoreService for $userType: $userId', tag: 'RideFirestoreService');
      
      // First verify Firebase/Firestore is properly initialized
      try {
        // Check if Firestore is accessible
        final instance = FirebaseFirestore.instance;
        AppLogger.info('Firestore instance obtained successfully', tag: 'RideFirestoreService');
        
        // Try a quick read operation
        final settings = await instance.settings;
        AppLogger.info('Firestore settings: persistenceEnabled=${settings.persistenceEnabled}', 
          tag: 'RideFirestoreService');
          
        // Try a simple write/read test
        final diagnosticRef = instance.collection('diagnostics').doc('service_check_$userId');
        await diagnosticRef.set({
          'lastCheck': FieldValue.serverTimestamp(),
          'userType': userType,
          'userId': userId
        });
        final docSnapshot = await diagnosticRef.get();
        if (docSnapshot.exists) {
          AppLogger.info('Firestore read/write test successful', tag: 'RideFirestoreService');
        } else {
          AppLogger.warning('Firestore write succeeded but read returned no document', 
            tag: 'RideFirestoreService');
        }
      } catch (firestoreError) {
        AppLogger.error('Firestore not properly initialized', 
          tag: 'RideFirestoreService', 
          error: firestoreError);
        throw Exception('Firestore not properly initialized: ${firestoreError.toString()}');
      }
      
      _userId = userId;
      _userType = userType;
      
      // Cancel any existing subscriptions first
      await _cancelAllSubscriptions();
      
      if (userType == 'driver') {
        await _initializeForDriver();
      } else if (userType == 'rider') {
        await _initializeForRider();
      } else {
        throw Exception('Invalid user type: $userType. Must be "driver" or "rider"');
      }
      
      _isInitialized = true;
      
      if (onConnectionStatusChanged != null) {
        onConnectionStatusChanged!('connected');
      }
      
      AppLogger.info('RideFirestoreService initialized successfully for $userType: $userId', 
        tag: 'RideFirestoreService');
      AppLogger.exit('initialize', tag: 'RideFirestoreService');
      
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize RideFirestoreService', 
        tag: 'RideFirestoreService', 
        error: e, 
        stackTrace: stackTrace);
      
      if (onError != null) {
        onError!('Failed to initialize service: ${e.toString()}');
      }
      
      return false;
    }
  }
  
  /// Cleanup resources
  Future<void> dispose() async {
    await _cancelAllSubscriptions();
    _userId = null;
    _userType = null;
    _currentRideId = null;
    _isInitialized = false;
  }
  
  /// Cancel all active subscriptions
  Future<void> _cancelAllSubscriptions() async {
    for (final subscription in _subscriptions.values) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
  
  /// Initialize for driver role
  Future<void> _initializeForDriver() async {
    AppLogger.enter('_initializeForDriver', tag: 'RideFirestoreService');
    
    // Set driver status to online
    await _setDriverOnlineStatus(true);
    
    // Start listening for new ride requests
    _listenForNewRideRequests();
    
    AppLogger.exit('_initializeForDriver', tag: 'RideFirestoreService');
  }
  
  /// Initialize for rider role
  Future<void> _initializeForRider() async {
    AppLogger.enter('_initializeForRider', tag: 'RideFirestoreService');
    
    // If rider has any active rides, start listening for updates
    final activeRideId = await _getActiveRideId();
    if (activeRideId != null) {
      _currentRideId = activeRideId;
      _listenForRideStatusUpdates(activeRideId);
    }
    
    AppLogger.exit('_initializeForRider', tag: 'RideFirestoreService');
  }
  
  /// Get active ride ID for the current user if any
  Future<String?> _getActiveRideId() async {
    if (_userId == null) return null;
    
    try {
      final querySnapshot = await _firestore
          .collection('rides')
          .where('riderId', isEqualTo: _userId)
          .where('status', whereIn: ['requested', 'accepted', 'driverArrived', 'inProgress'])
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.id;
      }
      
      return null;
    } catch (e) {
      AppLogger.error('Error getting active ride', tag: 'RideFirestoreService', error: e);
      return null;
    }
  }
  
  /// Set driver's online status
  Future<void> _setDriverOnlineStatus(bool isOnline) async {
    if (_userId == null || _userType != 'driver') return;
    
    try {
      await _firestore.collection('driversOnline').doc(_userId).set({
        'driverId': _userId,
        'isOnline': isOnline,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      AppLogger.info('Driver online status updated: $isOnline', tag: 'RideFirestoreService');
    } catch (e) {
      AppLogger.error('Error updating driver online status', tag: 'RideFirestoreService', error: e);
    }
  }
  
  /// Update driver location
  Future<void> updateDriverLocation({
    required double latitude,
    required double longitude,
  }) async {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot update driver location: not connected as driver', 
        tag: 'RideFirestoreService');
      return;
    }
    
    try {
      final geoPoint = GeoPoint(latitude, longitude);
      
      await _firestore.collection('driversOnline').doc(_userId).set({
        'driverId': _userId,
        'location': geoPoint,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      // If driver has an active ride, update location for that ride too
      if (_currentRideId != null) {
        await _firestore.collection('rides').doc(_currentRideId).set({
          'driverLocation': geoPoint,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
      
    } catch (e) {
      AppLogger.error('Error updating driver location', tag: 'RideFirestoreService', error: e);
    }
  }
  
  /// Update rider location
  Future<void> updateRiderLocation({
    required double latitude,
    required double longitude,
  }) async {
    if (_userId == null || _userType != 'rider') {
      AppLogger.warning('Cannot update rider location: not connected as rider', 
        tag: 'RideFirestoreService');
      return;
    }
    
    try {
      // If rider has an active ride, update location for that ride
      if (_currentRideId != null) {
        final geoPoint = GeoPoint(latitude, longitude);
        
        await _firestore.collection('rides').doc(_currentRideId).set({
          'riderLocation': geoPoint,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      AppLogger.error('Error updating rider location', tag: 'RideFirestoreService', error: e);
    }
  }
  
  /// Listen for new ride requests (driver only)
  void _listenForNewRideRequests() {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot listen for ride requests: not connected as driver', 
        tag: 'RideFirestoreService');
      return;
    }
    
    try {
      // Listen for new ride requests with status 'requested'
      final subscription = _firestore
          .collection('rides')
          .where('status', isEqualTo: 'requested')
          .snapshots()
          .listen((snapshot) {
            // Handle new ride requests
            for (var change in snapshot.docChanges) {
              if (change.type == DocumentChangeType.added) {
                final data = change.doc.data() as Map<String, dynamic>;
                data['id'] = change.doc.id; // Add document ID to the data
                
                AppLogger.info('New ride request received: ${change.doc.id}', tag: 'RideFirestoreService');
                
                if (onRideRequest != null) {
                  onRideRequest!(data);
                }
              }
            }
          }, onError: (e) {
            AppLogger.error('Error listening for ride requests', tag: 'RideFirestoreService', error: e);
            
            if (onError != null) {
              onError!('Error listening for ride requests: ${e.toString()}');
            }
          });
      
      _subscriptions['rideRequests'] = subscription;
    } catch (e) {
      AppLogger.error('Error setting up ride requests listener', tag: 'RideFirestoreService', error: e);
    }
  }
  
  /// Listen for ride status updates (for an active ride)
  void _listenForRideStatusUpdates(String rideId) {
    try {
      final subscription = _firestore
          .collection('rides')
          .doc(rideId)
          .snapshots()
          .listen((snapshot) {
            if (!snapshot.exists) {
              AppLogger.warning('Ride document does not exist: $rideId', tag: 'RideFirestoreService');
              return;
            }
            
            final data = snapshot.data() as Map<String, dynamic>;
            data['id'] = snapshot.id; // Add document ID to the data
            
            final String status = data['status'] ?? '';
            AppLogger.info('Ride status update: $rideId - $status', tag: 'RideFirestoreService');
            
            // Handle different status updates based on user type
            if (_userType == 'rider') {
              _handleRideStatusUpdateForRider(status, data);
            } else if (_userType == 'driver') {
              _handleRideStatusUpdateForDriver(status, data);
            }
          }, onError: (e) {
            AppLogger.error('Error listening for ride updates', tag: 'RideFirestoreService', error: e);
            
            if (onError != null) {
              onError!('Error listening for ride updates: ${e.toString()}');
            }
          });
      
      _subscriptions['rideStatus_$rideId'] = subscription;
    } catch (e) {
      AppLogger.error('Error setting up ride status listener', tag: 'RideFirestoreService', error: e);
    }
  }
  
  /// Handle ride status updates for rider
  void _handleRideStatusUpdateForRider(String status, Map<String, dynamic> data) {
    switch (status) {
      case 'accepted':
        if (onRideAccepted != null) {
          onRideAccepted!(data);
        }
        break;
      case 'driverArrived':
        if (onDriverArrived != null) {
          onDriverArrived!(data);
        }
        break;
      case 'inProgress':
        if (onRideStarted != null) {
          onRideStarted!(data);
        }
        break;
      case 'completed':
        if (onRideCompleted != null) {
          onRideCompleted!(data);
        }
        // Clear the current ride ID once completed
        _currentRideId = null;
        break;
      case 'cancelled':
        // Handle cancellation
        _currentRideId = null;
        break;
    }
  }
  
  /// Handle ride status updates for driver
  void _handleRideStatusUpdateForDriver(String status, Map<String, dynamic> data) {
    switch (status) {
      case 'cancelled':
        if (onRideCancelled != null) {
          onRideCancelled!(data['id']);
        }
        _currentRideId = null;
        break;
      // Add more cases for other status changes if needed
    }
  }
  
  /// Request a ride (rider only)
  Future<Map<String, dynamic>> requestRide({
    required double pickupLat,
    required double pickupLng,
    required double destinationLat,
    required double destinationLng,
    required String pickupAddress,
    required String destinationAddress,
    String? carType,
    String? paymentMethod,
    double? estimatedFare,
    String? notes,
  }) async {
    if (_userId == null || _userType != 'rider') {
      AppLogger.warning('Cannot request ride: not connected as rider', tag: 'RideFirestoreService');
      throw Exception('Only riders can request rides');
    }
    
    try {
      AppLogger.info('Requesting new ride from $pickupAddress to $destinationAddress',
          tag: 'RideFirestoreService');
      
      // Get rider info
      final User? user = _auth.currentUser;
      final String riderName = user?.displayName ?? 'Anonymous Rider';
      final String riderPhone = user?.phoneNumber ?? '';
      
      // Create ride document in Firestore
      final rideData = {
        'riderId': _userId,
        'riderName': riderName,
        'riderPhone': riderPhone,
        'pickupLocation': GeoPoint(pickupLat, pickupLng),
        'destinationLocation': GeoPoint(destinationLat, destinationLng),
        'pickupAddress': pickupAddress,
        'destinationAddress': destinationAddress,
        'carType': carType ?? 'economy',
        'paymentMethod': paymentMethod ?? 'cash',
        'estimatedFare': estimatedFare,
        'notes': notes,
        'status': 'requested',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Add the ride document to Firestore
      final docRef = await _firestore.collection('rides').add(rideData);
      final rideId = docRef.id;
      
      _currentRideId = rideId;
      
      // Start listening for updates on this ride
      _listenForRideStatusUpdates(rideId);
      
      AppLogger.info('Ride requested successfully: $rideId', tag: 'RideFirestoreService');
      
      // Return the ride data with ID
      return {
        ...rideData,
        'id': rideId,
      };
    } catch (e, stackTrace) {
      AppLogger.error('Error requesting ride', 
        tag: 'RideFirestoreService', 
        error: e, 
        stackTrace: stackTrace);
      
      if (onError != null) {
        onError!('Failed to request ride: ${e.toString()}');
      }
      
      throw Exception('Failed to request ride: ${e.toString()}');
    }
  }
  
  /// Accept a ride (driver only)
  Future<void> acceptRide(String rideId) async {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot accept ride: not connected as driver', tag: 'RideFirestoreService');
      throw Exception('Only drivers can accept rides');
    }
    
    try {
      AppLogger.info('Driver accepting ride: $rideId', tag: 'RideFirestoreService');
      
      // Get driver info
      final User? user = _auth.currentUser;
      final String driverName = user?.displayName ?? 'Anonymous Driver';
      final String driverPhone = user?.phoneNumber ?? '';
      
      // Update ride document in Firestore
      await _firestore.collection('rides').doc(rideId).update({
        'driverId': _userId,
        'driverName': driverName,
        'driverPhone': driverPhone,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      _currentRideId = rideId;
      
      // Start listening for updates on this ride
      _listenForRideStatusUpdates(rideId);
      
      AppLogger.info('Ride accepted successfully: $rideId', tag: 'RideFirestoreService');
    } catch (e) {
      AppLogger.error('Error accepting ride', tag: 'RideFirestoreService', error: e);
      
      if (onError != null) {
        onError!('Failed to accept ride: ${e.toString()}');
      }
      
      throw Exception('Failed to accept ride: ${e.toString()}');
    }
  }
  
  /// Update ride status (driver only)
  Future<void> updateRideStatus(String rideId, String status) async {
    if (_userId == null || _userType != 'driver') {
      AppLogger.warning('Cannot update ride status: not connected as driver', tag: 'RideFirestoreService');
      throw Exception('Only drivers can update ride status');
    }
    
    if (rideId != _currentRideId) {
      AppLogger.warning('Cannot update ride status: not the active ride', tag: 'RideFirestoreService');
      throw Exception('Cannot update ride status: not the active ride');
    }
    
    try {
      AppLogger.info('Updating ride status: $rideId -> $status', tag: 'RideFirestoreService');
      
      // Update fields based on status
      final updates = <String, dynamic>{
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Add specific timestamp based on status
      if (status == 'driverArrived') {
        updates['arrivedAt'] = FieldValue.serverTimestamp();
      } else if (status == 'inProgress') {
        updates['startedAt'] = FieldValue.serverTimestamp();
      } else if (status == 'completed') {
        updates['completedAt'] = FieldValue.serverTimestamp();
        _currentRideId = null;
      } else if (status == 'cancelled') {
        updates['cancelledAt'] = FieldValue.serverTimestamp();
        _currentRideId = null;
      }
      
      // Update ride document in Firestore
      await _firestore.collection('rides').doc(rideId).update(updates);
      
      AppLogger.info('Ride status updated successfully: $rideId -> $status', tag: 'RideFirestoreService');
    } catch (e) {
      AppLogger.error('Error updating ride status', tag: 'RideFirestoreService', error: e);
      
      if (onError != null) {
        onError!('Failed to update ride status: ${e.toString()}');
      }
      
      throw Exception('Failed to update ride status: ${e.toString()}');
    }
  }
  
  /// Cancel a ride (can be called by both rider and driver)
  Future<void> cancelRide(String rideId, {String? reason}) async {
    if (_userId == null) {
      AppLogger.warning('Cannot cancel ride: not connected', tag: 'RideFirestoreService');
      throw Exception('User not connected');
    }
    
    try {
      AppLogger.info('Cancelling ride: $rideId', tag: 'RideFirestoreService');
      
      // Update ride document in Firestore
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
        'cancelledBy': _userType,
        'cancellationReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      _currentRideId = null;
      
      AppLogger.info('Ride cancelled successfully: $rideId', tag: 'RideFirestoreService');
    } catch (e) {
      AppLogger.error('Error cancelling ride', tag: 'RideFirestoreService', error: e);
      
      if (onError != null) {
        onError!('Failed to cancel ride: ${e.toString()}');
      }
      
      throw Exception('Failed to cancel ride: ${e.toString()}');
    }
  }
  
  /// Get nearby drivers (rider only)
  Future<List<Map<String, dynamic>>> getNearbyDrivers({
    required double latitude, 
    required double longitude,
    double radius = 5.0, // km
    String? carType,
  }) async {
    if (_userId == null || _userType != 'rider') {
      AppLogger.warning('Cannot get nearby drivers: not connected as rider', tag: 'RideFirestoreService');
      throw Exception('Only riders can get nearby drivers');
    }
    
    try {
      AppLogger.info('Fetching nearby drivers at ($latitude, $longitude) within ${radius}km', 
        tag: 'RideFirestoreService');
      
      // This is a simple implementation and doesn't use true geospatial queries
      // For production, you would use Firebase Extensions like GeoFirestore or a cloud function
      final querySnapshot = await _firestore
          .collection('driversOnline')
          .where('isOnline', isEqualTo: true)
          .get();
      
      final List<Map<String, dynamic>> nearbyDrivers = [];
      
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        final driverLocation = data['location'] as GeoPoint?;
        
        if (driverLocation != null) {
          // Calculate distance - in a production app, you'd use a proper geo query
          final double distance = _calculateDistance(
            latitude, longitude,
            driverLocation.latitude, driverLocation.longitude
          );
          
          // Check if driver is within radius
          if (distance <= radius) {
            // Check car type if specified
            if (carType != null) {
              final driverCarType = data['carType'] as String?;
              if (driverCarType != carType) continue;
            }
            
            // Add driver to results
            nearbyDrivers.add({
              'driverId': doc.id,
              'location': {
                'latitude': driverLocation.latitude,
                'longitude': driverLocation.longitude,
              },
              'distance': distance,
              ...data,
            });
          }
        }
      }
      
      AppLogger.info('Found ${nearbyDrivers.length} nearby drivers', tag: 'RideFirestoreService');
      
      if (onNearbyDriversReceived != null) {
        onNearbyDriversReceived!(nearbyDrivers);
      }
      
      return nearbyDrivers;
    } catch (e) {
      AppLogger.error('Error fetching nearby drivers', tag: 'RideFirestoreService', error: e);
      
      if (onError != null) {
        onError!('Failed to fetch nearby drivers: ${e.toString()}');
      }
      
      return [];
    }
  }
  
  /// Calculate distance between two coordinates using the Haversine formula
  double _calculateDistance(
    double lat1, double lon1, 
    double lat2, double lon2
  ) {
    const double earthRadius = 6371; // km
    
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(lon2 - lon1);
    
    final double a = 
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.sin(dLon / 2) * math.sin(dLon / 2) * math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2));
    final double c = 2 * math.asin(math.sqrt(a));
    
    return earthRadius * c;
  }
  
  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}
