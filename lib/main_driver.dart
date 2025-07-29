import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'features/driver/screens/driver_dashboard_screen.dart';
import 'features/driver/screens/driver_profile_screen.dart';
import 'features/driver/screens/trip_history_screen.dart';
import 'features/driver/screens/earnings_dashboard_screen.dart';
import 'features/driver/screens/performance_analytics_screen.dart';
import 'features/driver/screens/document_management_screen.dart';
import 'features/driver/screens/emergency_safety_screen.dart';
import 'features/driver/screens/driver_settings_screen.dart';
import 'features/driver/screens/notification_management_screen.dart';
import 'screens/firebase_debug_screen.dart';
import 'screens/firebase_ride_test_screen.dart';
import 'screens/error_recovery_screen.dart'; // Import our new error screen
import 'features/driver/screens/enhanced_ride_tracking_screen.dart';
import 'features/driver/widgets/driver_drawer.dart';
import 'features/driver/widgets/ride_request_dialog.dart';
import 'features/driver/screens/ride_progress_screen.dart';
import 'services/ride_socket_service_fixed.dart';  // Using minimal service for testing
import 'services/socket_initializer.dart';  // Added socket initializer service
import 'features/driver/services/ride_state_service.dart';
import 'features/auth/screens/login_screen.dart';
// Firebase services
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/firebase_service.dart';
import 'services/auth_firebase_adapter.dart'; // Firebase adapter for AuthService
import 'services/ride_firestore_service.dart'; // Add new Firestore service
import 'features/auth/screens/register_screen.dart';
import 'features/auth/services/auth_service.dart';
import 'utils/app_logger_fixed.dart';
import 'utils/firebase_flavor_initializer.dart'; // Import the new flavor-aware initializer
import 'config/app_config.dart';
import 'dart:convert';

// Export these so main.dart can import them
export 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RideSocketService rideSocketService = RideSocketService();
final RideFirestoreService rideFirestoreService = RideFirestoreService();
final RideStateService rideStateService = RideStateService();

Future<void> main() async {
  // Wrap everything in a try-catch to prevent app from crashing on startup
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Set app flavor to driver
    AppConfig.setDriverApp();
    
    AppLogger.info('Starting Driver app initialization', tag: 'DriverApp');
    
    try {
      AppLogger.info('Initializing Firebase in main_driver.dart', tag: 'DriverApp');
      
      // Initialize Firebase using our flavor-aware initializer with better error handling
      bool firebaseInitialized = false;
      try {
        firebaseInitialized = await FirebaseFlavorInitializer.initialize();
      } catch (e, stackTrace) {
        AppLogger.error('Unhandled exception during Firebase initialization', 
          tag: 'DriverApp', error: e, stackTrace: stackTrace);
        // Continue without Firebase
      }
      
      if (firebaseInitialized) {
        AppLogger.info('Firebase initialized successfully for Driver app', tag: 'DriverApp');
        
        try {
          await initializeFirebase();
          AppLogger.info('initializeFirebase() completed successfully', tag: 'DriverApp');
        } catch (e, stackTrace) {
          AppLogger.error('Error in additional Firebase setup', 
            tag: 'DriverApp', error: e, stackTrace: stackTrace);
          // Continue with app initialization
        }
      } else {
        AppLogger.warning('Firebase initialization failed, continuing with limited functionality', tag: 'DriverApp');
        // You could show a user-friendly message here about limited functionality
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error initializing Firebase in main_driver.dart', 
        tag: 'App',
        error: e,
        stackTrace: stackTrace);
      // Continue app initialization despite Firebase error
    }
    
    // Run the actual app
    runDriverApp();
  } catch (e, stackTrace) {
    AppLogger.error('Critical error during app startup', 
      tag: 'DriverApp', error: e, stackTrace: stackTrace);
    
    // Show error recovery screen instead of crashing
    runApp(ErrorRecoveryScreen(
      errorMessage: 'The application encountered an error during initialization. Please try again or contact support.',
      onRetry: () {
        // Restart the app or try again
        main();
      },
    ));
    return; // Don't continue with normal app initialization
  }
}

void runDriverApp() {
  // Register socket initializer for driver app (legacy - will be replaced by Firebase)
  SocketInitializerService().driverSocketInitializer = initializeDriverSocket;
  
  AppLogger.info('Determining initial route for driver app', tag: 'DriverApp');
  
  // Use async initialization in a more robust way
  _initializeDriverAppAsync();
}

// Separate async initialization to avoid blocking the main thread
Future<void> _initializeDriverAppAsync() async {
  try {
    // Check if user is logged in - using Firebase Auth adapter
    final authService = AuthFirebaseAdapter();
    final isLoggedIn = await authService.isLoggedIn();
    final userRole = await authService.getUserRole();
    
    String initialRoute = '/login';
    if (isLoggedIn && userRole == 'driver') {
      initialRoute = '/driver-dashboard';
    }
    
    AppLogger.info('Launching Driver app with initial route: $initialRoute', tag: 'DriverApp');
    
    // Run the app with the determined route
    runApp(DriverApp(initialRoute: initialRoute));
  } catch (e, stackTrace) {
    AppLogger.error('Auth check failed, defaulting to login screen', 
      tag: 'DriverApp', error: e, stackTrace: stackTrace);
    
    // Fallback: Run with login screen
    runApp(DriverApp(initialRoute: '/login'));
  }
}

// Changed to public for external access
void initializeDriverSocket(String driverId) {
  AppLogger.enter('initializeDriverSocket', tag: 'DriverApp');
  
  // Setup error handling callbacks
  rideSocketService.onConnectionStatusChanged = (status) {
    AppLogger.info('📶 Driver connection status: $status', tag: 'DriverApp');
  };

  rideSocketService.onError = (error) {
    AppLogger.error('❌ Driver socket error: $error', tag: 'DriverApp');
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      _showErrorSnackBar(context, error);
    }
  };

  // Setup ride cancellation handling
  rideSocketService.onRideCancelled = (rideId) {
    AppLogger.info('🚫 Ride cancelled by rider: $rideId', tag: 'DriverApp');
    final context = navigatorKey.currentState?.context;
    if (context != null && rideStateService.currentRideId == rideId) {
      _showInfoSnackBar(context, 'Ride has been cancelled by the rider');
      rideStateService.resetRideState();
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  };

  // Add driver location getter
  rideSocketService.getDriverLocation = () {
    // Return the current location from the ride state service
    final location = rideStateService.driverLocation;
    if (location != null) {
      AppLogger.debug('Sending driver location: lat=${location.latitude}, lng=${location.longitude}, available=${rideStateService.isDriverAvailable}', tag: 'DriverApp');
      return {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'isAvailable': rideStateService.isDriverAvailable,
      };
    }
    AppLogger.warning('Driver location not available for update', tag: 'DriverApp');
    return null;
  };
  
  // Start tracking driver location
  _startDriverLocationTracking();

  // Make sure driver is set to available by default
  try {
    rideStateService.isDriverAvailable = true;
  } catch (e) {
    AppLogger.error('Error setting driver availability: $e', tag: 'DriverApp');
  }
  
  // Connect to socket with all necessary callbacks
  rideSocketService.connect(
    userId: driverId,
    userType: 'driver',
    onRideRequest: (rideData) {
      AppLogger.info('📥 Received ride request: ${jsonEncode(rideData)}', tag: 'DriverApp');

      final context = navigatorKey.currentState?.context;
      if (context != null) {
        try {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext dialogContext) => RideRequestDialogFixed(
              rideData: rideData,
              onAccept: () {
                try {
                  AppLogger.info('Driver accepting ride: ${rideData['rideId']}', tag: 'DriverApp');
                  Navigator.of(dialogContext).pop();

                  // Save current ride ID
                  rideStateService.currentRideId = rideData['id'] ?? rideData['rideId'];
                  
                  // Prepare data in the format the backend expects
                  final acceptData = {
                    'riderId': rideData['riderId'],
                    'pickupLocation': rideData['pickupLocation'],
                    'dropoffLocation': rideData['dropoffLocation'],
                    'lat': rideData['lat'],
                    'lng': rideData['lng'],
                    // Driver info for the acceptance
                    'name': 'Driver Name', // TODO: Get from profile
                    'carModel': 'Toyota Camry', // TODO: Get from profile
                    'licensePlate': 'ABC123', // TODO: Get from profile
                    'rating': 4.8, // TODO: Get from profile
                  };

                  // Accept the ride using correct ride ID
                  final rideId = rideData['id'] ?? rideData['rideId'];
                  rideSocketService.acceptRide(rideId, acceptData);

                  // Navigate to ride tracking screen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RideProgressScreen(rideData: rideData),
                    ),
                  );
                } catch (e) {
                  AppLogger.error('❌ Error accepting ride: $e', tag: 'DriverApp');
                  _showErrorSnackBar(context, 'Failed to accept ride: $e');
                }
              },
              onReject: () {
                try {
                  final rideId = rideData['id'] ?? rideData['rideId'];
                  AppLogger.info('Driver rejecting ride: $rideId', tag: 'DriverApp');
                  rideSocketService.rejectRide(rideId);
                  Navigator.of(dialogContext).pop();
                } catch (e) {
                  AppLogger.error('❌ Error rejecting ride: $e', tag: 'DriverApp');
                }
              },
            ),
          );
        } catch (e) {
          AppLogger.error('❌ Error showing ride request dialog: $e', tag: 'DriverApp');
          _showErrorSnackBar(context, 'Failed to show ride request: $e');
        }
      } else {
        AppLogger.warning('❌ No context available to show ride request dialog', tag: 'DriverApp');
      }
    },
  );
  
  AppLogger.exit('initializeDriverSocket', tag: 'DriverApp');
}

// New method to initialize Firebase Firestore for drivers
void initializeDriverFirestore(String driverId) {
  AppLogger.enter('initializeDriverFirestore', tag: 'DriverApp');
  
  // Initialize Firestore service with callbacks
  rideFirestoreService.onConnectionStatusChanged = (status) {
    AppLogger.info('📶 Driver Firestore connection status: $status', tag: 'DriverApp');
  };

  rideFirestoreService.onError = (error) {
    AppLogger.error('❌ Driver Firestore error: $error', tag: 'DriverApp');
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      _showErrorSnackBar(context, error);
    }
  };

  rideFirestoreService.onRideRequest = (rideData) {
    AppLogger.info('📥 Received ride request via Firestore: ${jsonEncode(rideData)}', tag: 'DriverApp');
    
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      try {
        // Add request to state service to track it
        rideStateService.addIncomingRideRequest(rideData);
        
        // Show ride request dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) => RideRequestDialogFixed(
            rideData: rideData,
            onAccept: () {
              AppLogger.info('Driver accepted ride request via Firestore: ${rideData['id']}', tag: 'DriverApp');
              // Update ride status in Firestore
              rideFirestoreService.acceptRide(rideData['id']).then((_) {
                // Navigate to the ride progress screen
                Navigator.pushNamed(
                  context, 
                  '/ride-progress', 
                  arguments: rideData
                );
              }).catchError((e) {
                AppLogger.error('Error accepting ride', tag: 'DriverApp', error: e);
                _showErrorSnackBar(context, 'Failed to accept ride: ${e.toString()}');
              });
            },
            onReject: () {
              AppLogger.info('Driver declined ride request via Firestore: ${rideData['id']}', tag: 'DriverApp');
              // No action needed for declining in Firestore
              // The request will remain available for other drivers
            },
          ),
        );
      } catch (e) {
        AppLogger.error('❌ Error showing ride request dialog: $e', tag: 'DriverApp');
        _showErrorSnackBar(context, 'Failed to show ride request: $e');
      }
    } else {
      AppLogger.warning('❌ No context available to show ride request dialog', tag: 'DriverApp');
    }
  };

  rideFirestoreService.onRideCancelled = (rideId) {
    AppLogger.info('🚫 Ride cancelled by rider: $rideId', tag: 'DriverApp');
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      _showWarningSnackBar(context, 'Ride has been cancelled by the rider');
      
      // Close ride progress screen if open
      Navigator.of(context).popUntil((route) => route.settings.name != '/ride-progress');
    }
  };
  
  // Initialize the Firestore service
  rideFirestoreService.initialize(
    userId: driverId,
    userType: 'driver',
  ).then((success) {
    if (success) {
      AppLogger.info('Driver Firestore service initialized successfully', tag: 'DriverApp');
    } else {
      AppLogger.error('Failed to initialize driver Firestore service', tag: 'DriverApp');
    }
  });
  
  AppLogger.exit('initializeDriverFirestore', tag: 'DriverApp');
}

class DriverApp extends StatelessWidget {
  final String initialRoute;
  
  const DriverApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ahmed Taxi Driver',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF101010),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white70),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1E1E1E),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.grey,
        ),
      ),
      initialRoute: initialRoute,
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(userType: 'driver'),
        '/driver-dashboard': (context) => const DriverDashboardScreen(),
        '/driver-profile': (context) => const DriverProfileScreen(),
        '/trip-history': (context) => const TripHistoryScreen(),
        '/earnings-dashboard': (context) => const EarningsDashboardScreen(),
        '/performance-analytics': (context) => const PerformanceAnalyticsScreen(),
        '/document-management': (context) => const DocumentManagementScreen(),
        '/emergency-safety': (context) => const EmergencySafetyScreen(),
        '/driver-settings': (context) => const DriverSettingsScreen(),
        '/notification-management': (context) => const NotificationManagementScreen(),
        '/firebase-debug': (context) => const FirebaseDebugScreen(),
        '/firebase-ride-test': (context) => const FirebaseRideTestScreen(),
        '/enhanced-ride-tracking': (context) => EnhancedRideTrackingScreen(rideData: _getDummyRideData()),
        '/ride-progress': (context) => RideProgressScreen(rideData: _getDummyRideData()),
      },
    );
  }
  
  // Helper method to provide dummy ride data for routes that require it
  static Map<String, dynamic> _getDummyRideData() {
    return {
      'id': 'dummy_ride_123',
      'status': 'in_progress',
      'pickupAddress': 'Test Pickup Address',
      'destinationAddress': 'Test Destination Address',
      'fare': 25.50,
      'rider': {
        'id': 'dummy_rider_456',
        'name': 'Test Rider',
        'rating': 4.8,
      },
      'startTime': DateTime.now().subtract(Duration(minutes: 15)).toIso8601String(),
      'pickupLocation': {
        'lat': 37.7749,
        'lng': -122.4194,
      },
      'destinationLocation': {
        'lat': 37.7849,
        'lng': -122.4094,
      },
    };
  }
}

class DriverMainScreen extends StatefulWidget {
  const DriverMainScreen({super.key});

  @override
  State<DriverMainScreen> createState() => _DriverMainScreenState();
}

class _DriverMainScreenState extends State<DriverMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DriverDashboardScreen(),
    const TripHistoryScreen(),
    const EarningsDashboardScreen(),
    const DriverProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleLogout() async {
    AppLogger.enter('_handleLogout', tag: 'DriverApp');
    try {
      final authService = AuthService();
      await authService.logout();
      
      // Disconnect socket
      rideSocketService.disconnect();
      
      // Navigate to login screen
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      }
      AppLogger.info('Driver logged out successfully', tag: 'DriverApp');
    } catch (e) {
      AppLogger.error('❌ Logout error: $e', tag: 'DriverApp');
      if (mounted) {
        _showErrorSnackBar(context, 'Failed to logout: $e');
      }
    }
    AppLogger.exit('_handleLogout', tag: 'DriverApp');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: DriverDrawer(onLogout: _handleLogout),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFF1E1E1E),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Earnings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// Global variable to store the latest position
Timer? _locationUpdateTimer;

Future<void> _startDriverLocationTracking() async {
  AppLogger.enter('_startDriverLocationTracking', tag: 'DriverApp');
  
  // Cancel any existing timer
  _locationUpdateTimer?.cancel();
  
  try {
    // Check permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        AppLogger.warning('Location permissions denied', tag: 'DriverApp');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      AppLogger.warning('Location permissions permanently denied', tag: 'DriverApp');
      return;
    }
    
    // Get the current position immediately
    _updateDriverLocationFromGPS();
    
    // Set up periodic location updates
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateDriverLocationFromGPS();
    });
    
    AppLogger.info('Driver location tracking started', tag: 'DriverApp');
  } catch (e) {
    AppLogger.error('Error setting up driver location tracking: $e', tag: 'DriverApp');
  }
  
  AppLogger.exit('_startDriverLocationTracking', tag: 'DriverApp');
}

Future<void> _updateDriverLocationFromGPS() async {
  try {
    final position = await Geolocator.getCurrentPosition();
    rideStateService.updateDriverLocation({
      'latitude': position.latitude,
      'longitude': position.longitude
    });
    AppLogger.debug('Updated driver location: ${position.latitude}, ${position.longitude}', tag: 'DriverApp');
  } catch (e) {
    AppLogger.error('Error getting driver location: $e', tag: 'DriverApp');
  }
}

void _showErrorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.red.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

void _showWarningSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.orange.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

void _showInfoSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.blue.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

void _showSuccessSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.green.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}