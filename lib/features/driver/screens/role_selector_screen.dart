// lib/screens/role_selector_screen.dart
import 'package:flutter/material.dart';
import 'driver_home_screen.dart';
import '../../../features/rider/screens/rider_dashboard_screen.dart';

class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  void _navigateToRole(BuildContext context, String role) {
    if (role == 'rider') {
      Navigator.pushReplacementNamed(context, '/rider-dashboard');
    } else if (role == 'driver') {
      Navigator.pushReplacementNamed(context, '/driver-dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Select Role'),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[900],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              onPressed: () => _navigateToRole(context, 'rider'),
              child: const Text('Continue as Rider'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              onPressed: () => _navigateToRole(context, 'driver'),
              child: const Text('Continue as Driver'),
            ),
          ],
        ),
      ),
    );
  }
}