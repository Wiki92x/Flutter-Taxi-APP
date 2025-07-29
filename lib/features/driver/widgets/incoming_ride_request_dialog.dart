// lib/features/driver/widgets/incoming_ride_request_dialog.dart
import 'package:flutter/material.dart';

class IncomingRideRequestDialog extends StatelessWidget {
  final String pickup;
  final String dropoff;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const IncomingRideRequestDialog({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Incoming Ride Request',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pickup Location: $pickup'),
          const SizedBox(height: 8),
          Text('Drop-off Location: $dropoff'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onReject,
          child: const Text('Reject'),
        ),
        ElevatedButton(
          onPressed: onAccept,
          child: const Text('Accept'),
        ),
      ],
    );
  }
}