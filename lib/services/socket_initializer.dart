// lib/services/socket_initializer.dart
import 'package:flutter/material.dart';
import '../utils/app_logger_fixed.dart';

// Function types for socket initialization
typedef SocketInitializer = void Function(String userId);

// Singleton class to store socket initializer functions
class SocketInitializerService {
  static final SocketInitializerService _instance = SocketInitializerService._internal();
  
  factory SocketInitializerService() {
    return _instance;
  }
  
  SocketInitializerService._internal();
  
  // Socket initializers
  SocketInitializer? driverSocketInitializer;
  SocketInitializer? riderSocketInitializer;
  
  // Initialize socket based on user role
  void initializeSocket(String userId, String role) {
    AppLogger.enter('initializeSocket', tag: 'SocketInitializerService');
    AppLogger.info('Initializing socket for $role: $userId', tag: 'SocketInitializerService');
    
    if (role == 'driver' && driverSocketInitializer != null) {
      driverSocketInitializer!(userId);
      AppLogger.info('Driver socket initialized', tag: 'SocketInitializerService');
    } else if (role == 'rider' && riderSocketInitializer != null) {
      riderSocketInitializer!(userId);
      AppLogger.info('Rider socket initialized', tag: 'SocketInitializerService');
    } else {
      AppLogger.warning('No socket initializer found for role: $role', tag: 'SocketInitializerService');
    }
    
    AppLogger.exit('initializeSocket', tag: 'SocketInitializerService');
  }
}
