// lib/services/firebase_service.dart
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_logger_fixed.dart';

// This will be auto-generated later
import '../firebase_options.dart';

/// A comprehensive Firebase service for the taxi app
/// Handles authentication, user data, ride requests, and real-time updates
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  
  factory FirebaseService() {
    return _instance;
  }
  
  FirebaseService._internal();
  
  // Firebase instances
  late FirebaseAuth _auth;
  late FirebaseFirestore _firestore;
  late FirebaseDatabase _realtimeDb;
  
  bool _initialized = false;
  
  // Initialize Firebase
  Future<void> initialize() async {
    if (_initialized) return;
    
    AppLogger.info('Initializing Firebase', tag: 'FirebaseService');
    
    try {
      // Print platform info for debugging
      AppLogger.info('Platform: ${defaultTargetPlatform.toString()}', tag: 'FirebaseService');
      
      // On macOS, try initializing with default options first
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        try {
          await Firebase.initializeApp();
        } catch (e) {
          AppLogger.info('Falling back to platform-specific options on macOS', tag: 'FirebaseService');
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        }
      } else {
        // For other platforms, use the standard approach
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _realtimeDb = FirebaseDatabase.instance;
      
      AppLogger.info('Firebase initialized successfully', tag: 'FirebaseService');
      _initialized = true;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize Firebase: ${e.toString()}', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      
      throw Exception('Firebase initialization failed: ${e.toString()}');
    }
  }
  
  // AUTH METHODS
  
  /// Register a new user with email and password
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      AppLogger.enter('registerWithEmailAndPassword', tag: 'FirebaseService');
      AppLogger.info('Registering new user with email: $email, role: $role', tag: 'FirebaseService');
      
      // Create the user account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Add user details to Firestore
      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'name': name,
          'email': email,
          'phone': phone,
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        // Update display name
        await userCredential.user!.updateDisplayName(name);
        
        // Save user role to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', role);
        await prefs.setString('user_id', userCredential.user!.uid);
        
        AppLogger.info('User registered successfully: ${userCredential.user!.uid}', tag: 'FirebaseService');
      }
      
      AppLogger.exit('registerWithEmailAndPassword', tag: 'FirebaseService');
      return userCredential;
    } catch (e, stackTrace) {
      AppLogger.error('Registration failed', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email, 
    required String password
  }) async {
    try {
      AppLogger.enter('signInWithEmailAndPassword', tag: 'FirebaseService');
      AppLogger.info('Signing in user with email: $email', tag: 'FirebaseService');
      
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Get user role from Firestore
      if (userCredential.user != null) {
        final userDoc = await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();
            
        if (userDoc.exists) {
          final role = userDoc.data()?['role'] as String?;
          
          // Save user role to shared preferences
          if (role != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_role', role);
            await prefs.setString('user_id', userCredential.user!.uid);
            
            AppLogger.info('User signed in: ${userCredential.user!.uid} ($role)', 
              tag: 'FirebaseService');
          }
        }
      }
      
      AppLogger.exit('signInWithEmailAndPassword', tag: 'FirebaseService');
      return userCredential;
    } catch (e, stackTrace) {
      AppLogger.error('Sign in failed', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Sign in with phone number
  Future<void> signInWithPhone({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      AppLogger.enter('signInWithPhone', tag: 'FirebaseService');
      AppLogger.info('Starting phone authentication: $phoneNumber', tag: 'FirebaseService');
      
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: verificationFailed,
        codeSent: codeSent,
        codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
      );
      
      AppLogger.exit('signInWithPhone', tag: 'FirebaseService');
    } catch (e, stackTrace) {
      AppLogger.error('Phone authentication failed', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Sign out the current user
  Future<void> signOut() async {
    try {
      AppLogger.enter('signOut', tag: 'FirebaseService');
      await _auth.signOut();
      
      // Clear preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      
      AppLogger.info('User signed out', tag: 'FirebaseService');
      AppLogger.exit('signOut', tag: 'FirebaseService');
    } catch (e, stackTrace) {
      AppLogger.error('Sign out failed', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Check if user is signed in
  bool isUserSignedIn() {
    return _auth.currentUser != null;
  }
  
  /// Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }
  
  /// Get current user role from SharedPreferences
  Future<String?> getUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('user_role');
    } catch (e) {
      return null;
    }
  }
  
  // RIDE MANAGEMENT METHODS
  
  /// Create a new ride request
  Future<String> createRideRequest({
    required String riderId,
    required Map<String, dynamic> pickupLocation,
    required Map<String, dynamic> dropoffLocation,
    required String carType,
    String? paymentMethod,
    double? estimatedFare,
  }) async {
    try {
      AppLogger.enter('createRideRequest', tag: 'FirebaseService');
      AppLogger.info('Creating ride request for rider: $riderId', tag: 'FirebaseService');
      
      // Create ride request in Firestore
      final rideRef = _firestore.collection('rides').doc();
      
      await rideRef.set({
        'riderId': riderId,
        'status': 'requested',
        'pickupLocation': pickupLocation,
        'dropoffLocation': dropoffLocation,
        'carType': carType,
        'paymentMethod': paymentMethod ?? 'cash',
        'estimatedFare': estimatedFare,
        'createdAt': FieldValue.serverTimestamp(),
        'driverId': null,
        'rideStarted': false,
        'rideCompleted': false,
      });
      
      // Add to realtime database for faster driver notifications
      await _realtimeDb.ref('ride_requests/${rideRef.id}').set({
        'riderId': riderId,
        'status': 'requested',
        'pickupLat': pickupLocation['latitude'],
        'pickupLng': pickupLocation['longitude'],
        'dropoffLat': dropoffLocation['latitude'],
        'dropoffLng': dropoffLocation['longitude'],
        'carType': carType,
        'timestamp': ServerValue.timestamp,
      });
      
      AppLogger.info('Ride request created with ID: ${rideRef.id}', tag: 'FirebaseService');
      AppLogger.exit('createRideRequest', tag: 'FirebaseService');
      
      return rideRef.id;
    } catch (e, stackTrace) {
      AppLogger.error('Failed to create ride request', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Update driver location in real-time
  Future<void> updateDriverLocation({
    required String driverId,
    required double latitude,
    required double longitude,
    required bool isOnline,
  }) async {
    try {
      await _realtimeDb.ref('driver_locations/$driverId').set({
        'latitude': latitude,
        'longitude': longitude,
        'isOnline': isOnline,
        'lastUpdated': ServerValue.timestamp,
      });
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update driver location', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
    }
  }
  
  /// Get nearby drivers (within specific radius)
  Stream<List<Map<String, dynamic>>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required double radiusInKm,
  }) {
    // This is a simplified version - you'd typically use Firebase Geoqueries or Cloud Functions
    // For a production app, implement a more sophisticated solution with GeoFirestore
    
    return _realtimeDb.ref('driver_locations')
      .orderByChild('isOnline')
      .equalTo(true)
      .onValue
      .map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        
        List<Map<String, dynamic>> drivers = [];
        
        data.forEach((key, value) {
          final driver = Map<String, dynamic>.from(value as Map);
          driver['id'] = key;
          
          // Calculate distance
          final driverLat = driver['latitude'] as double;
          final driverLng = driver['longitude'] as double;
          
          final distance = _calculateDistance(
            latitude, longitude, driverLat, driverLng);
          
          // Only include drivers within radius
          if (distance <= radiusInKm) {
            driver['distance'] = distance;
            drivers.add(driver);
          }
        });
        
        // Sort by distance
        drivers.sort((a, b) => (a['distance'] as double)
          .compareTo(b['distance'] as double));
        
        return drivers;
      });
  }
  
  /// Listen for ride requests (for drivers)
  Stream<List<Map<String, dynamic>>> getAvailableRideRequests({
    required double driverLat,
    required double driverLng,
    required double maxDistanceInKm,
    required String carType,
  }) {
    return _realtimeDb.ref('ride_requests')
      .orderByChild('status')
      .equalTo('requested')
      .onValue
      .map((event) {
        final data = event.snapshot.value as Map<dynamic, dynamic>?;
        if (data == null) return [];
        
        List<Map<String, dynamic>> requests = [];
        
        data.forEach((key, value) {
          final request = Map<String, dynamic>.from(value as Map);
          request['id'] = key;
          
          // Only include requests for the driver's car type
          if (request['carType'] != carType) return;
          
          // Calculate distance to pickup
          final pickupLat = request['pickupLat'] as double;
          final pickupLng = request['pickupLng'] as double;
          
          final distance = _calculateDistance(
            driverLat, driverLng, pickupLat, pickupLng);
          
          // Only include requests within max distance
          if (distance <= maxDistanceInKm) {
            request['distance'] = distance;
            requests.add(request);
          }
        });
        
        // Sort by distance
        requests.sort((a, b) => (a['distance'] as double)
          .compareTo(b['distance'] as double));
        
        return requests;
      });
  }
  
  /// Accept a ride request (for drivers)
  Future<void> acceptRideRequest({
    required String rideId,
    required String driverId,
    required Map<String, dynamic> driverLocation,
    required String driverName,
    required String? vehicleInfo,
  }) async {
    try {
      AppLogger.enter('acceptRideRequest', tag: 'FirebaseService');
      AppLogger.info('Driver $driverId accepting ride $rideId', tag: 'FirebaseService');
      
      // Update Firestore
      await _firestore.collection('rides').doc(rideId).update({
        'driverId': driverId,
        'status': 'accepted',
        'driverLocation': driverLocation,
        'driverName': driverName,
        'vehicleInfo': vehicleInfo,
        'acceptedAt': FieldValue.serverTimestamp(),
      });
      
      // Update Realtime DB
      await _realtimeDb.ref('ride_requests/$rideId').update({
        'status': 'accepted',
        'driverId': driverId,
      });
      
      AppLogger.info('Ride request accepted successfully', tag: 'FirebaseService');
      AppLogger.exit('acceptRideRequest', tag: 'FirebaseService');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to accept ride request', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Get current ride status (for both rider and driver)
  Stream<Map<String, dynamic>?> getCurrentRideStatus(String rideId) {
    return _firestore.collection('rides').doc(rideId)
      .snapshots()
      .map((snapshot) => 
        snapshot.exists ? snapshot.data() as Map<String, dynamic> : null);
  }
  
  /// Update ride status
  Future<void> updateRideStatus({
    required String rideId,
    required String status,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      if (additionalData != null) {
        data.addAll(additionalData);
      }
      
      await _firestore.collection('rides').doc(rideId).update(data);
      
      // Update realtime db
      await _realtimeDb.ref('ride_requests/$rideId').update({
        'status': status,
      });
    } catch (e, stackTrace) {
      AppLogger.error('Failed to update ride status', 
        tag: 'FirebaseService', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  // UTILITY METHODS
  
  /// Calculate distance between two coordinates in kilometers
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // in kilometers
    
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);
    
    final double a = 
        (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLon / 2) * sin(dLon / 2));
        
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }
  
  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }
}

// Simple wrapper function to initialize Firebase in main.dart
Future<void> initializeFirebase() async {
  await FirebaseService().initialize();
}
