// lib/features/rider/screens/ride_history_screen.dart
import 'dart:ui';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';

class RideHistoryScreen extends StatelessWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> rideHistory = [
      {
        'date': '2025-07-17',
        'pickup': 'Al-Mansour, Baghdad',
        'dropoff': 'Zayouna, Baghdad',
        'fare': '6,000 IQD',
        'status': 'Completed'
      },
      {
        'date': '2025-07-15',
        'pickup': 'Erbil Citadel',
        'dropoff': 'Family Mall',
        'fare': '4,500 IQD',
        'status': 'Completed'
      },
      {
        'date': '2025-07-12',
        'pickup': 'Basra Stadium',
        'dropoff': 'Ashar Street',
        'fare': '7,000 IQD',
        'status': 'Cancelled'
      },
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withAlphaValue(0.3),
        elevation: 0,
        title: const Text('Ride History', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0E0E0E), Color(0xFF1C1C1C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rideHistory.length,
            itemBuilder: (context, index) {
              final ride = rideHistory[index];
              final isCompleted = ride['status'] == 'Completed';

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withAlphaValue(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withAlphaValue(0.2)),
                      ),
                      child: ListTile(
                        leading: Icon(
                          Icons.local_taxi,
                          color: isCompleted ? Colors.greenAccent : Colors.redAccent,
                        ),
                        title: Text(
                          '${ride['pickup']} → ${ride['dropoff']}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                        subtitle: Text(
                          '${ride['date']} • ${ride['status']}',
                          style: TextStyle(color: Colors.white.withAlphaValue(0.7)),
                        ),
                        trailing: Text(
                          ride['fare'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}