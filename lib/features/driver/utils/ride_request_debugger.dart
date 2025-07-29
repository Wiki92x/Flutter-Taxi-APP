import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:http/http.dart' as http;

/// A utility to test sending ride requests directly from the app
class RideRequestDebugger {
  static const String backendUrl = 'https://ahmed-taxi-app-backend-nest-js.onrender.com';
  static const String defaultRiderId = '550e8400-e29b-41d4-a716-446655440001';
  
  /// Send a test ride request directly to the backend
  static Future<Map<String, dynamic>> sendTestRideRequest({
    String? driverId,
    String? riderId,
    BuildContext? context,
  }) async {
    // Generate a unique ride ID
    final String rideId = DateTime.now().millisecondsSinceEpoch.toString();
    
    // Create the request payload
    final payload = {
      'id': rideId,
      'pickupLocation': 'Debug Test Location',
      'dropoffLocation': 'Debug Test Destination',
      'lat': 25.3240733,
      'lng': 55.75418,
      'riderId': riderId ?? defaultRiderId,
      'vehicleType': 'comfort',
      'paymentMethod': 'Cash on Delivery',
      'estimatedFare': 42.0,
      'debug': true,
      'timestamp': DateTime.now().toIso8601String(),
      'targetDriver': driverId, // If specified, only send to this driver
    };
    
    print('📤 Sending test ride request: $payload');
    
    // If in UI context, show a snackbar
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sending test ride request...'),
          duration: Duration(seconds: 2),
        ),
      );
    }
    
    try {
      // Method 1: Try via direct socket.io connection
      final socket = IO.io(
        backendUrl,
        IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .build(),
      );
      
      // Create a completer to wait for connection
      final completer = Completer<void>();
      
      socket.onConnect((_) {
        print('✅ Socket connected, sending ride request');
        
        // Send via both event names to ensure compatibility
        socket.emit('request_ride', payload);
        socket.emit('new_ride_request', payload);
        
        print('✅ Test ride request sent via Socket.IO');
        
        // Wait a moment before closing connection
        Timer(const Duration(seconds: 2), () {
          socket.disconnect();
          completer.complete();
        });
      });
      
      socket.onError((e) {
        print('❌ Socket error: $e');
        socket.disconnect();
        // Don't complete here, we'll try HTTP as fallback
      });
      
      // Connect and wait up to 5 seconds
      socket.connect();
      
      try {
        await completer.future.timeout(const Duration(seconds: 5));
      } catch (e) {
        print('⚠️ Socket connection timed out or failed');
      }
      
      // Method 2: Also try via HTTP endpoint as fallback
      final uri = Uri.parse('$backendUrl/debug/test-ride-request');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );
      
      print('📥 HTTP Response: ${response.statusCode} - ${response.body}');
      
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Test ride request sent with ID: $rideId'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      return {
        'success': true,
        'rideId': rideId,
        'message': 'Test ride request sent',
        'httpStatus': response.statusCode,
      };
    } catch (e) {
      print('❌ Error sending test ride request: $e');
      
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test ride: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to send test ride request',
      };
    }
  }
  
  /// Check for active drivers on the backend
  static Future<Map<String, dynamic>> checkActiveDrivers({
    BuildContext? context,
  }) async {
    try {
      final uri = Uri.parse('$backendUrl/debug/active-drivers');
      final response = await http.get(uri);
      
      print('📥 Active drivers response: ${response.statusCode} - ${response.body}');
      
      // Try to parse the response as JSON
      Map<String, dynamic> data;
      try {
        data = json.decode(response.body);
      } catch (e) {
        data = {
          'error': 'Failed to parse JSON response',
          'rawResponse': response.body,
        };
      }
      
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Active drivers fetched: ${data['count'] ?? 'unknown'} drivers'),
            backgroundColor: Colors.blue,
          ),
        );
      }
      
      return {
        'success': true,
        'data': data,
        'httpStatus': response.statusCode,
      };
    } catch (e) {
      print('❌ Error checking active drivers: $e');
      
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking active drivers: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Failed to check active drivers',
      };
    }
  }
}
