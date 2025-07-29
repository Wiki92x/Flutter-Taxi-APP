import 'package:flutter/material.dart';
import 'config/app_config.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/rider/screens/rider_dashboard_screen.dart';
import 'features/driver/screens/driver_dashboard_screen.dart';
import 'features/auth/services/auth_service.dart';
import 'services/auth_firebase_adapter.dart'; // Using Firebase adapter
import 'utils/firebase_flavor_initializer.dart';
import 'utils/app_logger_fixed.dart';
import 'screens/error_recovery_screen.dart';
import 'main_rider.dart' as riderApp;
import 'main_driver.dart' as driverApp;
import 'dart:io'; // For Platform check

// Entry point with flavor detection logic
void main() async {
  // Wrap everything in a try-catch to prevent app from crashing on startup
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Check for flavor from command line args or environment
    final String? flavor = const String.fromEnvironment('FLAVOR');
    
    AppLogger.info('Detected flavor: $flavor', tag: 'App');
    
    // Based on flavor, call the appropriate main function
    if (flavor == 'rider') {
      AppLogger.info('Starting rider app', tag: 'App');
      await riderMain();
    } else if (flavor == 'driver') {
      AppLogger.info('Starting driver app', tag: 'App');
      await driverMain();
    } else {
      // Default behavior - determine by checking build configuration
      // This is a fallback when flavor isn't specified
      await determineAndRunApp();
    }
  } catch (e, stackTrace) {
    AppLogger.error('Critical error during app startup', 
      tag: 'App', error: e, stackTrace: stackTrace);
    
    // Show error recovery screen instead of crashing
    runApp(ErrorRecoveryScreen(
      errorMessage: 'The application encountered an error during initialization. Please try again or contact support.',
      onRetry: () {
        // Restart the app or try again
        main();
      },
    ));
  }
}

// Determine the app type based on package name or other factors
Future<void> determineAndRunApp() async {
  AppLogger.info('Determining app type', tag: 'App');
  
  // Try to determine the app flavor using package name
  final String packageName = FirebaseFlavorInitializer.getPackageName();
  
  if (packageName.contains('rider')) {
    AppLogger.info('Determined app type: Rider', tag: 'App');
    await riderMain();
  } else if (packageName.contains('driver')) {
    AppLogger.info('Determined app type: Driver', tag: 'App');
    await driverMain();
  } else {
    // Default to general app
    AppLogger.info('Using default app (general)', tag: 'App');
    await generalMain();
  }
}

// Rider-specific main function - this calls main_rider.dart directly
Future<void> riderMain() async {
  AppLogger.info('Setting up rider app configuration', tag: 'App');
  
  // Set rider app flavor first
  AppConfig.setRiderApp();
  
  // Import and call the rider main function
  try {
    // Call the main function from main_rider.dart directly
    await riderApp.main();
    AppLogger.info('Rider app loaded successfully', tag: 'App');
  } catch (e, stackTrace) {
    AppLogger.error('Failed to load rider app', 
      tag: 'App', error: e, stackTrace: stackTrace);
    
    // Fallback: Show error recovery screen
    runApp(ErrorRecoveryScreen(
      errorMessage: 'Failed to load rider app. Please try again.',
      onRetry: () => riderMain(),
    ));
  }
}

// Driver-specific main function - this calls main_driver.dart directly
Future<void> driverMain() async {
  AppLogger.info('Setting up driver app configuration', tag: 'App');
  
  // Set driver app flavor first
  AppConfig.setDriverApp();
  
  // Import and call the driver main function
  try {
    // Call the main function from main_driver.dart directly
    await driverApp.main();
    AppLogger.info('Driver app loaded successfully', tag: 'App');
  } catch (e, stackTrace) {
    AppLogger.error('Failed to load driver app', 
      tag: 'App', error: e, stackTrace: stackTrace);
    
    // Fallback: Show error recovery screen
    runApp(ErrorRecoveryScreen(
      errorMessage: 'Failed to load driver app. Please try again.',
      onRetry: () => driverMain(),
    ));
  }
}

// General (non-flavor specific) main function
Future<void> generalMain() async {
  // Set general app flavor
  AppConfig.appFlavor = 'general';
  
  // Check if user is logged in using Firebase adapter for consistency
  final authService = AuthFirebaseAdapter();
  final isLoggedIn = await authService.isLoggedIn();
  final userRole = await authService.getUserRole();
  
  String initialRoute = '/login';
  if (isLoggedIn) {
    initialRoute = userRole == 'driver' ? '/driver-dashboard' : '/rider-dashboard';
  }
  
  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ahmed Taxi',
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
        '/driver-dashboard': (context) => const DriverDashboardScreen(),
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'mainIncrementCounter',
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
      // drawer: DriverDrawer(
      //   onLogout: () {
      //     // Add your logout logic here
      //     // For example: Navigator.of(context).pushReplacementNamed('/login');
      //   },
      // ),
    );
  }
}
