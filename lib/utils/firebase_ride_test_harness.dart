// lib/utils/firebase_ride_test_harness.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/ride_firestore_service.dart';
import '../utils/app_logger_fixed.dart';
import 'dart:async';

/// A test harness for Firebase-based ride flow
/// This class provides methods to test the ride request and response flow between Rider and Driver apps
class FirebaseRideTestHarness {
  // Singleton pattern
  static final FirebaseRideTestHarness _instance = FirebaseRideTestHarness._internal();
  factory FirebaseRideTestHarness() => _instance;
  FirebaseRideTestHarness._internal();
  
  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Service instance
  final RideFirestoreService _rideService = RideFirestoreService();
  
  // Test ride IDs
  String? _testRideId;
  Timer? _testTimer;
  
  /// Reset all test data
  Future<void> resetTestData() async {
    try {
      AppLogger.info('Resetting test data', tag: 'TestHarness');
      
      // Cancel any active test
      _testTimer?.cancel();
      
      // Clean up any test rides
      if (_testRideId != null) {
        await _firestore.collection('rides').doc(_testRideId).delete();
        _testRideId = null;
      }
      
      AppLogger.info('Test data reset complete', tag: 'TestHarness');
    } catch (e) {
      AppLogger.error('Error resetting test data', tag: 'TestHarness', error: e);
      rethrow;
    }
  }
  
  /// Simulate a rider requesting a ride
  Future<Map<String, dynamic>> simulateRiderRequest({
    required BuildContext context,
    String? riderId,
  }) async {
    try {
      AppLogger.info('Simulating rider request', tag: 'TestHarness');
      
      // Use provided rider ID or current user ID
      final String userId = riderId ?? _auth.currentUser?.uid ?? 'test-rider-id';
      
      // Create test ride request data
      final rideRequest = await _rideService.requestRide(
        pickupLat: 37.7749,
        pickupLng: -122.4194,
        destinationLat: 37.7833,
        destinationLng: -122.4167,
        pickupAddress: "123 Main St, San Francisco, CA",
        destinationAddress: "Ferry Building, San Francisco, CA",
        carType: "economy",
        paymentMethod: "cash",
        estimatedFare: 15.00,
      );
      
      _testRideId = rideRequest['id'];
      AppLogger.info('Test ride request created: $_testRideId', tag: 'TestHarness');
      
      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test ride request created: $_testRideId'),
          backgroundColor: Colors.green,
        ),
      );
      
      return rideRequest;
    } catch (e) {
      AppLogger.error('Error simulating rider request', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      rethrow;
    }
  }
  
  /// Simulate a driver accepting a ride
  Future<void> simulateDriverAccept({
    required BuildContext context,
    required String rideId,
    String? driverId,
  }) async {
    try {
      AppLogger.info('Simulating driver acceptance for ride: $rideId', tag: 'TestHarness');
      
      // Use provided driver ID or current user ID
      final String userId = driverId ?? _auth.currentUser?.uid ?? 'test-driver-id';
      
      // Make sure we're initialized as a driver
      await _rideService.initialize(userId: userId, userType: 'driver');
      
      // Accept the ride
      await _rideService.acceptRide(rideId);
      
      AppLogger.info('Test ride accepted by driver', tag: 'TestHarness');
      
      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test ride accepted: $rideId'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      AppLogger.error('Error simulating driver acceptance', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      rethrow;
    }
  }
  
  /// Simulate a driver arriving at pickup location
  Future<void> simulateDriverArrived({
    required BuildContext context,
    required String rideId,
  }) async {
    try {
      AppLogger.info('Simulating driver arrival for ride: $rideId', tag: 'TestHarness');
      
      // Update ride status
      await _rideService.updateRideStatus(rideId, 'driverArrived');
      
      AppLogger.info('Test driver arrived', tag: 'TestHarness');
      
      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Driver arrived at pickup location'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      AppLogger.error('Error simulating driver arrival', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      rethrow;
    }
  }
  
  /// Simulate ride starting
  Future<void> simulateRideStart({
    required BuildContext context,
    required String rideId,
  }) async {
    try {
      AppLogger.info('Simulating ride start for ride: $rideId', tag: 'TestHarness');
      
      // Update ride status
      await _rideService.updateRideStatus(rideId, 'inProgress');
      
      AppLogger.info('Test ride started', tag: 'TestHarness');
      
      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ride started'),
          backgroundColor: Colors.blue,
        ),
      );
    } catch (e) {
      AppLogger.error('Error simulating ride start', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      rethrow;
    }
  }
  
  /// Simulate ride completion
  Future<void> simulateRideComplete({
    required BuildContext context,
    required String rideId,
  }) async {
    try {
      AppLogger.info('Simulating ride completion for ride: $rideId', tag: 'TestHarness');
      
      // Update ride status
      await _rideService.updateRideStatus(rideId, 'completed');
      
      AppLogger.info('Test ride completed', tag: 'TestHarness');
      
      // Show confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ride completed'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      AppLogger.error('Error simulating ride completion', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      
      rethrow;
    }
  }
  
  /// Run full end-to-end test of the ride flow
  Future<void> runFullRideFlowTest({
    required BuildContext context,
    String? riderId,
    String? driverId,
  }) async {
    try {
      AppLogger.info('Starting full ride flow test', tag: 'TestHarness');
      
      // Reset any existing test data
      await resetTestData();
      
      // Step 1: Simulate rider request
      final rideRequest = await simulateRiderRequest(context: context, riderId: riderId);
      final String rideId = rideRequest['id'];
      
      // Show progress
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Step 1/5: Ride requested - waiting for driver to accept'),
          duration: Duration(seconds: 3),
        ),
      );
      
      // Step 2: Wait a bit and then simulate driver acceptance
      await Future.delayed(const Duration(seconds: 3));
      await simulateDriverAccept(context: context, rideId: rideId, driverId: driverId);
      
      // Show progress
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Step 2/5: Ride accepted - driver is on the way'),
          duration: Duration(seconds: 3),
        ),
      );
      
      // Step 3: Wait a bit and then simulate driver arrival
      await Future.delayed(const Duration(seconds: 3));
      await simulateDriverArrived(context: context, rideId: rideId);
      
      // Show progress
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Step 3/5: Driver arrived - waiting for passenger'),
          duration: Duration(seconds: 3),
        ),
      );
      
      // Step 4: Wait a bit and then simulate ride start
      await Future.delayed(const Duration(seconds: 3));
      await simulateRideStart(context: context, rideId: rideId);
      
      // Show progress
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Step 4/5: Ride in progress - heading to destination'),
          duration: Duration(seconds: 3),
        ),
      );
      
      // Step 5: Wait a bit and then simulate ride completion
      await Future.delayed(const Duration(seconds: 3));
      await simulateRideComplete(context: context, rideId: rideId);
      
      // Show final confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Step 5/5: Ride completed - test finished successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 5),
        ),
      );
      
      AppLogger.info('Full ride flow test completed successfully', tag: 'TestHarness');
    } catch (e) {
      AppLogger.error('Error in full ride flow test', tag: 'TestHarness', error: e);
      
      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test failed: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
  
  /// Get all active ride requests for testing/debugging
  Future<List<Map<String, dynamic>>> getActiveRideRequests() async {
    try {
      AppLogger.info('Fetching active ride requests', tag: 'TestHarness');
      
      final querySnapshot = await _firestore
          .collection('rides')
          .where('status', isEqualTo: 'requested')
          .get();
      
      final List<Map<String, dynamic>> rides = [];
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;
        rides.add(data);
      }
      
      AppLogger.info('Found ${rides.length} active ride requests', tag: 'TestHarness');
      return rides;
    } catch (e) {
      AppLogger.error('Error fetching active ride requests', tag: 'TestHarness', error: e);
      return [];
    }
  }
  
  /// Check if Firestore is properly set up and accessible
  Future<Map<String, dynamic>> checkFirestoreSetup() async {
    try {
      AppLogger.info('Checking Firestore setup', tag: 'TestHarness');
      
      final results = <String, dynamic>{};
      
      // Check if we can write to Firestore
      final docRef = await _firestore.collection('diagnostics').add({
        'timestamp': FieldValue.serverTimestamp(),
        'test': 'Firestore write test',
      });
      
      results['writeSuccessful'] = true;
      results['testDocumentId'] = docRef.id;
      
      // Check if we can read from Firestore
      final docSnapshot = await docRef.get();
      results['readSuccessful'] = docSnapshot.exists;
      
      // Clean up the test document
      await docRef.delete();
      results['cleanupSuccessful'] = true;
      
      AppLogger.info('Firestore setup check completed: ${results.toString()}', tag: 'TestHarness');
      return results;
    } catch (e) {
      AppLogger.error('Error checking Firestore setup', tag: 'TestHarness', error: e);
      return {
        'error': e.toString(),
        'writeSuccessful': false,
        'readSuccessful': false,
      };
    }
  }
}
