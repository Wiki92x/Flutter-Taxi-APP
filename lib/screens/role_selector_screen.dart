import 'package:flutter/material.dart';
import '../../features/driver/screens/driver_dashboard_screen.dart';
import '../../features/rider/screens/rider_dashboard_screen.dart';

class RoleSelectorScreen extends StatelessWidget {
  const RoleSelectorScreen({super.key});

  void _navigateToRole(BuildContext context, String role) {
    if (role == 'rider') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RiderDashboardScreen()),
      );
    } else if (role == 'driver') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DriverDashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Your Role')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _navigateToRole(context, 'rider'),
              child: const Text('I am a Rider'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _navigateToRole(context, 'driver'),
              child: const Text('I am a Driver'),
            ),
          ],
        ),
      ),
    );
  }
}