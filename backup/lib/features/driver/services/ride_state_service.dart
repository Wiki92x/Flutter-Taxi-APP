// lib/features/driver/services/ride_state_service.dart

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

class RideStateService extends ChangeNotifier {
  static final RideStateService _instance = RideStateService._internal();
  factory RideStateService() => _instance;
  
  RideStatus _currentStatus = RideStatus.idle;
  Map<String, dynamic>? _currentRide;
  String? _riderId;
  double _currentEarnings = 0.0;
  int _tripCount = 0;
  bool _isOnline = false;

  // Constructor to load persistent state
  RideStateService._internal() {
    _loadPersistedState();
  }

  // Getters
  RideStatus get currentStatus => _currentStatus;
  Map<String, dynamic>? get currentRide => _currentRide;
  String? get riderId => _riderId;
  double get currentEarnings => _currentEarnings;
  int get tripCount => _tripCount;
  bool get isOnline => _isOnline;
  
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

  // Start ride (rider got in)
  void startTrip() {
    AppLogger.debug('startTrip', tag: 'RideStateService');
    _currentStatus = RideStatus.inProgress;
    AppLogger.debug('Trip started with rider: $_riderId', tag: 'RideStateService');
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
  
  // Get trip duration in minutes (mock)
  int getTripDuration() {
    AppLogger.debug('getTripDuration', tag: 'RideStateService');
    // In a real app, this would be calculated based on start and end times
    return 18; // Mock duration in minutes
  }
}
