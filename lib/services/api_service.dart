import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Base URL for API endpoints - Use different URLs based on platform
  String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000'; // Android emulator host mapping
    } else {
      return 'http://localhost:3000'; // iOS Simulator, macOS, web
    }
  }
  
  // Get auth token from SharedPreferences
  Future<String?> _getAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }
  
  // Add auth headers to requests
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': token != null ? 'Bearer $token' : '',
    };
  }
  
  // Fetch trip history
  Future<List<Map<String, dynamic>>> fetchTripHistory() async {
    // In a real implementation, this would make an HTTP request
    // For now, return mock data
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    
    return [
      {
        'id': '1',
        'date': '2025-07-22',  // Today
        'time': '09:30 AM',
        'pickup': '123 Main St, City',
        'dropoff': '456 Park Ave, City',
        'distance': '3.5 km',
        'duration': '15 min',
        'fare': 12.50,
        'riderName': 'John D.',
        'rating': 4.8,
      },
      {
        'id': '2',
        'date': '2025-07-22',  // Today
        'time': '01:45 PM',
        'pickup': '789 Oak Rd, City',
        'dropoff': '101 Pine St, City',
        'distance': '5.2 km',
        'duration': '22 min',
        'fare': 18.75,
        'riderName': 'Sarah M.',
        'rating': 5.0,
      },
      {
        'id': '3',
        'date': '2025-07-21',  // Yesterday
        'time': '10:15 AM',
        'pickup': '555 Elm St, City',
        'dropoff': '777 Maple Ave, City',
        'distance': '4.0 km',
        'duration': '18 min',
        'fare': 15.25,
        'riderName': 'Robert K.',
        'rating': 4.5,
      },
      {
        'id': '4',
        'date': '2025-07-21',  // Yesterday
        'time': '03:30 PM',
        'pickup': '222 Cedar Ln, City',
        'dropoff': '333 Birch Dr, City',
        'distance': '8.1 km',
        'duration': '25 min',
        'fare': 22.50,
        'riderName': 'Emma T.',
        'rating': 4.7,
      },
      {
        'id': '5',
        'date': '2025-07-20',  // Day before yesterday
        'time': '11:20 AM',
        'pickup': '444 Walnut Ave, City',
        'dropoff': '555 Cherry St, City',
        'distance': '6.3 km',
        'duration': '21 min',
        'fare': 19.25,
        'riderName': 'Michael P.',
        'rating': 4.9,
      }
    ];
  }
  
  // Fetch driver statistics
  Future<Map<String, dynamic>> fetchDriverStats() async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    return {
      'totalRides': 142,
      'totalEarnings': 2567.50,
      'avgRating': 4.8,
      'completionRate': 95.2,
      'cancelRate': 3.5,
      'onlineHours': 487,
    };
  }
  
  // Fetch today's summary
  Future<Map<String, dynamic>> fetchTodaySummary() async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    return {
      'rides': 5,
      'earnings': 87.50,
      'onlineHours': 6.5,
      'distance': 42.3, // in kilometers
    };
  }
  
  // Update driver profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      // In real implementation, make API call
      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }
  
  // Update driver location
  Future<bool> updateDriverLocation(double latitude, double longitude) async {
    try {
      // Simulating API call
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } catch (e) {
      print('Error updating location: $e');
      return false;
    }
  }
  
  // Upload document (e.g., license, insurance)
  Future<bool> uploadDocument(String documentType, String filePath) async {
    try {
      // In real implementation, this would be a multipart request
      await Future.delayed(const Duration(seconds: 2));
      return true;
    } catch (e) {
      print('Error uploading document: $e');
      return false;
    }
  }
  
  // Report an emergency
  Future<bool> reportEmergency(Map<String, dynamic> emergencyData) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (e) {
      print('Error reporting emergency: $e');
      return false;
    }
  }
}
