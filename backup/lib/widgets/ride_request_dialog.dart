import 'package:flutter/material.dart';

class RideRequestDialog extends StatelessWidget {
  final Map<String, dynamic> rideData;
  const RideRequestDialog({super.key, required this.rideData});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Ride Request'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Pickup: ${rideData['pickupLocation']}'),
          Text('Dropoff: ${rideData['dropoffLocation']}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            // TODO: Accept logic
          },
          child: const Text('Accept'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Decline'),
        ),
      ],
    );
  }
}