// lib/features/rider/screens/request_ride_screen.dart
import 'dart:ui';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import 'package:ahmed_taxi_clean/services/ride_socket_service.dart';
import 'package:ahmed_taxi_clean/utils/app_logger_fixed.dart';
import '../../../main_rider.dart';

class RequestRideScreen extends StatelessWidget {
  const RequestRideScreen({super.key});

  void _sendRequest(BuildContext context) {
    final rideData = {
      'riderId': 'rider_123', // replace with real ID in production
      'pickupLocation': 'Baghdad University',
      'dropoffLocation': 'Tahrir Square',
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Use the unified socket service
    rideSocketService.requestRide(rideData);
    AppLogger.info('Ride request sent from RequestRideScreen', tag: 'RequestRideScreen');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ride request sent'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green.shade600,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: const CustomAppBar(title: 'Request Ride'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0E0E0E), Color(0xFF1C1C1C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlphaValue(0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withAlphaValue(0.3)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_taxi,
                        size: 64,
                        color: Colors.blue.shade400,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Ready to Request?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Send a ride request to available drivers in your area.',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withAlphaValue(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () => _sendRequest(context),
                          child: const Text(
                            'Send Ride Request',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}