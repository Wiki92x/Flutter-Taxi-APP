import 'package:flutter/material.dart';
import 'features/auth/screens/login_screen.dart';
import 'utils/app_logger_fixed.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  AppLogger.info('Starting simple rider app for login testing', tag: 'RiderApp');
  
  runApp(SimpleRiderApp());
}

class SimpleRiderApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ahmed Taxi - Rider',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
