import 'package:flutter/material.dart';
import 'features/rider/screens/rider_dashboard_screen.dart';
import 'features/rider/screens/ride_booking_screen.dart';
import 'features/rider/screens/ride_history_screen.dart';
import 'features/rider/screens/rider_profile_screen.dart';
import 'features/rider/screens/rider_settings_screen.dart';
import 'features/rider/screens/rider_notifications_screen.dart';
import 'features/rider/screens/payment_methods_screen.dart';
import 'features/rider/screens/ride_rating_screen.dart';
import 'features/rider/screens/live_ride_tracking_screen.dart';
import 'features/rider/screens/digital_wallet_screen.dart';
import 'features/rider/screens/referral_system_screen.dart';
import 'screens/firebase_debug_screen.dart';
import 'screens/firebase_ride_test_screen.dart';
import 'screens/error_recovery_screen.dart'; // Import our new error screen
import 'features/rider/widgets/rider_drawer.dart';
import 'services/ride_socket_service_fixed.dart'; 
import 'services/socket_initializer.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/services/auth_service.dart';
// Firebase services
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/firebase_service.dart';
import 'services/auth_firebase_adapter.dart';
import 'services/ride_firestore_service.dart'; // Add new Firestore service
import 'utils/app_logger_fixed.dart';
import 'utils/firebase_flavor_initializer.dart'; // Import the new flavor-aware initializer
import 'config/app_config.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

// Export these so main.dart can import them
export 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RideSocketService rideSocketService = RideSocketService();
final RideFirestoreService rideFirestoreService = RideFirestoreService();

Future<void> main() async {
  // Wrap everything in a try-catch to prevent app from crashing on startup
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Set app flavor to rider
    AppConfig.setRiderApp();
    
    AppLogger.info('Starting Rider app initialization', tag: 'RiderApp');
    
    // Initialize Firebase using our flavor-aware initializer
    bool firebaseInitialized = false;
    try {
      firebaseInitialized = await FirebaseFlavorInitializer.initialize();
    } catch (e, stackTrace) {
      AppLogger.error('Unhandled exception during Firebase initialization', 
        tag: 'RiderApp', error: e, stackTrace: stackTrace);
      // Continue without Firebase
    }
    
    if (firebaseInitialized) {
      AppLogger.info('Firebase initialized successfully for Rider app', tag: 'RiderApp');
      try {
        // Continue with any additional Firebase setup
        await initializeFirebase();
      } catch (e, stackTrace) {
        AppLogger.error('Error in additional Firebase setup', 
          tag: 'RiderApp', error: e, stackTrace: stackTrace);
        // Continue with app initialization
      }
    } else {
      AppLogger.warning('Firebase initialization failed, continuing with limited functionality', tag: 'RiderApp');
      // You could show a user-friendly message here about limited functionality
    }
    
    // Run the actual app
    runRiderApp();
  } catch (e, stackTrace) {
    AppLogger.error('Critical error during app startup', 
      tag: 'RiderApp', error: e, stackTrace: stackTrace);
    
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

// Function to actually run the Rider app UI
void runRiderApp() {
  // Register socket initializer for rider app (legacy - will be replaced by Firebase)
  SocketInitializerService().riderSocketInitializer = initializeRiderSocket;
  
  AppLogger.info('Determining initial route for rider app', tag: 'RiderApp');
  
  // Use async initialization in a more robust way
  _initializeRiderAppAsync();
}

// Separate async initialization to avoid blocking the main thread
Future<void> _initializeRiderAppAsync() async {
  try {
    // DEBUG: Uncomment the next line to force logout for testing
    // const bool forceLogout = true;  // TEMPORARILY DISABLED FOR REGISTRATION TESTING
    const bool forceLogout = false;
    
    // Check if user is logged in - using backend AuthService (consistent with login screen)
    final authService = AuthService();
    
    if (forceLogout) {
      AppLogger.info('DEBUG: Force logout enabled, clearing auth state', tag: 'RiderApp');
      await authService.logout();
    }
    
    final isLoggedIn = await authService.isLoggedIn();
    final userRole = await authService.getUserRole();
    
    String initialRoute = '/login';
    if (isLoggedIn && userRole == 'rider') {
      initialRoute = '/rider-dashboard';
    }
    
    AppLogger.info('Launching Rider app with initial route: $initialRoute (forceLogout: $forceLogout)', tag: 'RiderApp');
    
    // Run the app with the determined route
    runApp(RiderApp(initialRoute: initialRoute));
  } catch (e, stackTrace) {
    AppLogger.error('Auth check failed, defaulting to login screen', 
      tag: 'RiderApp', error: e, stackTrace: stackTrace);
    
    // Fallback: Run with login screen
    runApp(RiderApp(initialRoute: '/login'));
  }
}

class RiderApp extends StatelessWidget {
  final String initialRoute;
  
  const RiderApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ahmed Taxi Rider',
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
        '/register': (context) => const RegisterScreen(userType: 'rider'),
        '/rider-dashboard': (context) => const RiderDashboardScreen(),
        '/ride-booking': (context) => const RideBookingScreen(),
        '/ride-history': (context) => const RideHistoryScreen(),
        '/rider-profile': (context) => const RiderProfileScreen(),
        '/rider-settings': (context) => const RiderSettingsScreen(),
        '/rider-notifications': (context) => const RiderNotificationsScreen(),
        '/payment-methods': (context) => const PaymentMethodsScreen(),
        '/ride-rating': (context) => RideRatingScreen(rideData: _getDummyRideData()),
        '/live-ride-tracking': (context) => LiveRideTrackingScreen(rideData: _getDummyRideData()),
        '/digital-wallet': (context) => const DigitalWalletScreen(),
        '/referral-system': (context) => const ReferralSystemScreen(),
        '/firebase-debug': (context) => const FirebaseDebugScreen(),
        '/firebase-ride-test': (context) => const FirebaseRideTestScreen(),
      },
    );
  }
  
  // Helper method to provide dummy ride data for routes that require it
  static Map<String, dynamic> _getDummyRideData() {
    return {
      'id': 'dummy_ride_123',
      'status': 'completed',
      'pickupAddress': 'Test Pickup Address',
      'destinationAddress': 'Test Destination Address',
      'fare': 25.50,
      'driver': {
        'id': 'dummy_driver_456',
        'name': 'Test Driver',
        'rating': 4.8,
        'car': 'Toyota Camry',
        'licensePlate': 'ABC-123',
      },
      'startTime': DateTime.now().subtract(Duration(minutes: 30)).toIso8601String(),
      'endTime': DateTime.now().toIso8601String(),
    };
  }
}

class RiderMainScreen extends StatefulWidget {
  const RiderMainScreen({super.key});

  @override
  State<RiderMainScreen> createState() => _RiderMainScreenState();
}

class _RiderMainScreenState extends State<RiderMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const RiderDashboardScreen(),
    const RideBookingScreen(),
    const RideHistoryScreen(),
    const RiderProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _handleLogout() async {
    AppLogger.enter('_handleLogout', tag: 'RiderApp');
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
      AppLogger.info('Rider logged out successfully', tag: 'RiderApp');
    } catch (e) {
      AppLogger.error('❌ Logout error: $e', tag: 'RiderApp');
      if (mounted) {
        _showErrorSnackBar(context, 'Failed to logout: $e');
      }
    }
    AppLogger.exit('_handleLogout', tag: 'RiderApp');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: RiderDrawer(onLogout: _handleLogout),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1E1E1E),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_taxi),
            label: 'Book Ride',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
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
Position? _currentPosition;
Timer? _locationUpdateTimer;

void setupRiderLocationServices() {
  AppLogger.enter('setupRiderLocationServices', tag: 'RiderApp');
  
  // Start location updates if we can
  _startLocationTracking();
  
  // Note: Location services are now handled locally
  // The fixed socket service doesn't require a location getter
  
  AppLogger.exit('setupRiderLocationServices', tag: 'RiderApp');
}

Future<void> _startLocationTracking() async {
  AppLogger.enter('_startLocationTracking', tag: 'RiderApp');
  
  // Cancel any existing timer
  _locationUpdateTimer?.cancel();
  
  try {
    // Check permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        AppLogger.warning('Location permissions denied', tag: 'RiderApp');
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      AppLogger.warning('Location permissions permanently denied', tag: 'RiderApp');
      return;
    }
    
    // Get the current position immediately
    _updateCurrentLocation();
    
    // Set up periodic location updates
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateCurrentLocation();
    });
    
    AppLogger.info('Location tracking started', tag: 'RiderApp');
  } catch (e) {
    AppLogger.error('Error setting up location tracking: $e', tag: 'RiderApp');
  }
  
  AppLogger.exit('_startLocationTracking', tag: 'RiderApp');
}

Future<void> _updateCurrentLocation() async {
  try {
    final position = await Geolocator.getCurrentPosition();
    _currentPosition = position;
    AppLogger.debug('Updated rider location: ${position.latitude}, ${position.longitude}', tag: 'RiderApp');
  } catch (e) {
    AppLogger.error('Error getting location: $e', tag: 'RiderApp');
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

// Missing function that's causing the rider app to crash
void initializeRiderSocket(String riderId) {
  AppLogger.enter('initializeRiderSocket', tag: 'RiderApp');
  AppLogger.info('Initializing rider socket for: $riderId', tag: 'RiderApp');
  
  try {
    // Connect to ride socket service
    rideSocketService.connect(
      userId: riderId,
      userType: 'rider',
      onRideCancelled: (rideId) {
        AppLogger.info('❌ Ride cancelled: $rideId', tag: 'RiderApp');
        // Handle ride cancellation UI updates
      },
    );
    
    // Set up additional callbacks manually
    rideSocketService.onRideAccepted = (rideData) {
      AppLogger.info('✅ Ride accepted: ${rideData['id']}', tag: 'RiderApp');
      // Handle ride acceptance UI updates
    };
    
    AppLogger.info('✅ Rider socket initialized successfully', tag: 'RiderApp');
  } catch (e, stackTrace) {
    AppLogger.error('❌ Failed to initialize rider socket', 
      tag: 'RiderApp', error: e, stackTrace: stackTrace);
    // Don't crash the app, just log the error
  }
  
  AppLogger.exit('initializeRiderSocket', tag: 'RiderApp');
}