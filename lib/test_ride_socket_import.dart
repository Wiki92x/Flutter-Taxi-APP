import 'package:flutter/material.dart';
import 'services/ride_socket_service.dart';

void main() {
  // Test if we can create an instance
  final service = RideSocketService();
  print('RideSocketService instance created successfully: ${service.isConnected}');
}
