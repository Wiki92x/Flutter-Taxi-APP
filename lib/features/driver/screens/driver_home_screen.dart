// lib/features/driver/screens/driver_home_screen.dart
import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import 'package:ahmed_taxi_clean/features/driver/widgets/driver_drawer.dart';
import 'package:ahmed_taxi_clean/features/driver/widgets/incoming_ride_request_dialog.dart';
import '../../../../main_driver.dart' show driverSocketService;

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  @override
  void initState() {
    super.initState();
    driverSocketService.connect(
      driverId: '123', // TODO: Replace with actual driver ID from auth service
      onRideRequest: _handleRideRequest,
    );
  }
  
  void _handleRideRequest(Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (_) => IncomingRideRequestDialog(
        pickup: data['pickup'] ?? 'Unknown pickup',
        dropoff: data['dropoff'] ?? 'Unknown dropoff',
        onAccept: () {
          Navigator.of(context).pop();
          // TODO: Send accept event to backend
        },
        onReject: () {
          Navigator.of(context).pop();
          // TODO: Optionally send reject event
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Driver Home'),
      drawer: DriverDrawer(onLogout: () {
        // Add logout functionality
        Navigator.of(context).pushReplacementNamed('/login');
      }),
      body: const Center(
        child: Text(
          'Welcome, Driver!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}