// lib/features/driver/services/ride_state_service_fixed_complete.dart

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/app_logger_fixed.dart';

enum RideStatus {
  idle,           // No active ride
  heading,        // Heading to pickup
  arrived,        // Arrived at pickup
  inProgress,     // Ride in progress
  completed,      // Ride completed
}

class DriverLocation {
  final double latitude;
  final double longitude;
  
  DriverLocation({required this.latitude, required this.longitude});
}

class RideStateService extends ChangeNotifier {
  static final RideStateService _instance = RideStateService._internal();
  factory RideStateService() => _instance;
  
  RideStatus _currentStatus = RideStatus.idle;
  Map<String, dynamic>? _currentRide;
  String? _currentRideId;
  String? _riderId;
  double _currentEarnings = 0.0;
  int _tripCount = 0;
  bool _isOnline = false;
  bool _isAvailable = true; // Whether the driver is available for new rides
  
  // Driver's current location
  DriverLocation? _driverLocation;
  
  // Track trip start time
  DateTime? _tripStartTime;
  
  // List of incoming ride requests
  final List<Map<String, dynamic>> _incomingRideRequests = [];

  // Constructor to load persistent state
  RideStateService._internal() {
    _loadPersistedState();
  }

  // Getters
  RideStatus get currentStatus => _currentStatus;
  Map<String, dynamic>? get currentRide => _currentRide;
  String? get currentRideId => _currentRideId;
  set currentRideId(String? id) {
    _currentRideId = id;
    notifyListeners();
  }
  
  String? get riderId => _riderId;
  double get currentEarnings => _currentEarnings;
  int get tripCount => _tripCount;
  bool get isOnline => _isOnline;
  bool get isAvailable => _isAvailable;
  
  // Driver location getter
  DriverLocation? get driverLocation => _driverLocation;
  
  // Driver availability getter and setter
  bool get isDriverAvailable => _isAvailable;
  set isDriverAvailable(bool value) {
    if (_isAvailable != value) {
      _isAvailable = value;
      AppLogger.info('Driver availability changed to: $_isAvailable', tag: 'RideState');
      notifyListeners();
    }
  }
  
  // Update driver location
  void updateDriverLocation(dynamic position) {
    _driverLocation = DriverLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    notifyListeners();
  }
  
  String get statusText {
    switch (_currentStatus) {
      case RideStatus.idle:
        return 'No active ride';
      case RideStatus.heading:
        return 'Heading to pickup';
      case RideStatus.arrived:
        return 'Arrived at pickup';
      case RideStatus.inProgress:
        return 'Ride in progress';
      case RideStatus.completed:
        return 'Ride completed';
    }
  }
  
  // Load state from SharedPreferences
  Future<void> _loadPersistedState() async {
    try {
      AppLogger.debug('_loadPersistedState', tag: 'RideStateService');
      final prefs = await SharedPreferences.getInstance();
      
      // Load online/offline state
      _isOnline = prefs.getBool('driver_is_online') ?? false;
      AppLogger.debug('Loaded persisted online state: $_isOnline', tag: 'RideStateService');
      
      // Load earnings
      _currentEarnings = prefs.getDouble('driver_earnings') ?? 0.0;
      _tripCount = prefs.getInt('driver_trip_count') ?? 0;
      AppLogger.debug('Loaded persisted earnings: $_currentEarnings, trips: $_tripCount', tag: 'RideStateService');
      
      // Notify listeners in case any views are already bound
      notifyListeners();
    } catch (e) {
      AppLogger.error('Error loading persisted state: $e', tag: 'RideStateService');
    }
  }

  // Start new ride
  void startRide(Map<String, dynamic> rideData) {
    AppLogger.debug('startRide', tag: 'RideStateService');
    _currentRide = rideData;
    _riderId = rideData['riderId'];
    _currentStatus = RideStatus.heading;
    AppLogger.debug('Started new ride to pick up rider: ${rideData['riderId']}', tag: 'RideStateService');
    notifyListeners();
  }

  // Update ride status
  void updateStatus(RideStatus newStatus) {
    AppLogger.debug('updateStatus', tag: 'RideStateService');
    _currentStatus = newStatus;
    AppLogger.debug('Updated ride status to: ${newStatus.toString()}', tag: 'RideStateService');
    notifyListeners();
  }

  // Mark arrived at pickup
  void arrivedAtPickup() {
    AppLogger.debug('arrivedAtPickup', tag: 'RideStateService');
    _currentStatus = RideStatus.arrived;
    AppLogger.debug('Driver arrived at pickup location', tag: 'RideStateService');
    notifyListeners();
  }

  // Start trip (rider got in)
  void startTrip() {
    AppLogger.debug('startTrip', tag: 'RideStateService');
    _currentStatus = RideStatus.inProgress;
    
    // Record the trip start time
    _tripStartTime = DateTime.now();
    AppLogger.debug('Trip started with rider: $_riderId at ${_tripStartTime?.toIso8601String()}', tag: 'RideStateService');
    
    notifyListeners();
  }

  // Complete ride
  void completeRide({double? fare}) {
    AppLogger.debug('completeRide', tag: 'RideStateService');
    _currentStatus = RideStatus.completed;
    
    if (fare != null) {
      _currentEarnings += fare;
      _tripCount++;
      AppLogger.debug('Ride completed, fare added: $fare, total earnings: $_currentEarnings', tag: 'RideStateService');
      // Persist the earnings update
      _persistEarnings();
    } else {
      AppLogger.debug('Ride completed, no fare specified', tag: 'RideStateService');
    }
    
    notifyListeners();

    // Reset to idle after a brief delay
    Future.delayed(const Duration(seconds: 3), () {
      resetRide();
    });
  }

  // Reset ride state
  void resetRide() {
    AppLogger.debug('resetRide', tag: 'RideStateService');
    _currentRide = null;
    _riderId = null;
    _tripStartTime = null;
    _currentStatus = RideStatus.idle;
    AppLogger.debug('Ride state reset to idle', tag: 'RideStateService');
    notifyListeners();
  }

  // Toggle driver online status and persist the change
  bool toggleOnline() {
    AppLogger.debug('toggleOnline', tag: 'RideStateService');
    _isOnline = !_isOnline;
    AppLogger.debug('Driver toggled online status: $_isOnline', tag: 'RideStateService');
    
    // Persist the change
    _persistOnlineStatus();
    
    // Notify listeners
    notifyListeners();
    
    return _isOnline;
  }
  
  // Explicitly set online status
  void setOnlineStatus(bool online) {
    if (_isOnline != online) {
      AppLogger.debug('Setting driver online status: $online', tag: 'RideStateService');
      _isOnline = online;
      _persistOnlineStatus();
      notifyListeners();
    }
  }
  
  // Persist online status to SharedPreferences
  Future<void> _persistOnlineStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('driver_is_online', _isOnline);
      AppLogger.debug('Persisted online status: $_isOnline', tag: 'RideStateService');
    } catch (e) {
      AppLogger.error('Failed to persist online status: $e', tag: 'RideStateService');
    }
  }
  
  // Persist earnings data
  Future<void> _persistEarnings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('driver_earnings', _currentEarnings);
      await prefs.setInt('driver_trip_count', _tripCount);
      AppLogger.debug('Persisted earnings: $_currentEarnings, trips: $_tripCount', tag: 'RideStateService');
    } catch (e) {
      AppLogger.error('Failed to persist earnings data: $e', tag: 'RideStateService');
    }
  }
  
  // Get estimated fare (mock calculation)
  double getEstimatedFare() {
    AppLogger.debug('getEstimatedFare', tag: 'RideStateService');
    
    if (_currentRide == null) {
      AppLogger.debug('No current ride, returning default fare', tag: 'RideStateService');
      return 15.50; // Default fare
    }
    
    // In a real app, we would calculate this based on distance, time, etc.
    // This is just a mock implementation
    AppLogger.debug('Returning mock fare calculation', tag: 'RideStateService');
    return 15.50; // Mock fare in USD
  }
  
  // Get trip duration - Fixed to return a Duration object instead of int
  Duration getTripDuration() {
    AppLogger.debug('getTripDuration', tag: 'RideStateService');
    
    // If we have a trip start time, calculate actual duration
    if (_tripStartTime != null) {
      final now = DateTime.now();
      final difference = now.difference(_tripStartTime!);
      AppLogger.debug('Returning actual trip duration: ${difference.inMinutes} minutes', tag: 'RideStateService');
      return difference;
    }
    
    // Otherwise return a mock duration
    AppLogger.debug('Returning mock trip duration: 18 minutes', tag: 'RideStateService');
    return const Duration(minutes: 18); // Mock duration
  }
  
  // Mock driver location for testing
  void setMockLocation(double lat, double lng) {
    _driverLocation = DriverLocation(latitude: lat, longitude: lng);
    notifyListeners();
    AppLogger.debug('Set mock driver location: lat=$lat, lng=$lng', tag: 'RideStateService');
  }
  
  // Reset all ride state
  void resetRideState() {
    AppLogger.enter('resetRideState', tag: 'RideStateService');
    _currentStatus = RideStatus.idle;
    _currentRide = null;
    _currentRideId = null;
    _riderId = null;
    _tripStartTime = null;
    notifyListeners();
    AppLogger.info('Ride state reset', tag: 'RideStateService');
    AppLogger.exit('resetRideState', tag: 'RideStateService');
  }

  // Handle incoming ride requests 
  void onRideRequest(Map<String, dynamic> rideData) {
    AppLogger.enter('onRideRequest', tag: 'RideStateService');
    try {
      // Store the ride data but don't change status until accepted
      _currentRide = rideData;
      
      // Extract ride ID if available
      _currentRideId = rideData['rideId'] ?? rideData['id'];
      
      // Extract rider ID if available
      _riderId = rideData['riderId'];
      
      AppLogger.info('Received ride request: rideId=${_currentRideId}', tag: 'RideStateService');
      
      // Don't notify listeners - the dialog will show the request
      // This keeps the state unmodified until the driver accepts
    } catch (e) {
      AppLogger.error('❌ Error processing ride request: $e', tag: 'RideStateService');
    }
    AppLogger.exit('onRideRequest', tag: 'RideStateService');
  }

  // Add a new incoming ride request
  void addIncomingRideRequest(Map<String, dynamic> rideData) {
    _incomingRideRequests.add(rideData);
    AppLogger.info('Added incoming ride request: ${rideData['id']}', tag: 'RideStateService');
    notifyListeners();
  }
  
  // Remove a ride request (when accepted or declined)
  void removeIncomingRideRequest(String rideId) {
    _incomingRideRequests.removeWhere((request) => request['id'] == rideId);
    notifyListeners();
  }
  
  // Get all incoming ride requests
  List<Map<String, dynamic>> get incomingRideRequests => List.unmodifiable(_incomingRideRequests);
}
