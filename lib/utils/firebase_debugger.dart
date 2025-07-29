import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'app_logger_fixed.dart';

class FirebaseDebugResult {
  final bool isInitialized;
  final bool isAuthInitialized;
  final bool isFirestoreInitialized;
  final bool isRealtimeDBInitialized;
  final String? currentUserId;
  final String? userRole;
  final List<String> diagnosticMessages;
  final Map<String, dynamic> diagnosticData;
  final String? error;

  FirebaseDebugResult({
    required this.isInitialized,
    required this.isAuthInitialized,
    required this.isFirestoreInitialized,
    required this.isRealtimeDBInitialized,
    this.currentUserId,
    this.userRole,
    required this.diagnosticMessages,
    required this.diagnosticData,
    this.error,
  });
}

class FirebaseDebugger {
  /// Runs a comprehensive set of Firebase diagnostics
  static Future<FirebaseDebugResult> runDiagnostics() async {
    final results = <String, dynamic>{};
    final List<String> messages = [];
    String? error;
    bool isInitialized = false;
    bool isAuthInitialized = false;
    bool isFirestoreInitialized = false;
    bool isRealtimeDBInitialized = false;
    String? currentUserId;
    String? userRole;
    
    AppLogger.info('Starting Firebase diagnostics', tag: 'FirebaseDebugger');
    
    try {
      // Check platform
      results['platform'] = defaultTargetPlatform.toString();
      results['isWeb'] = kIsWeb;
      messages.add("Platform: ${defaultTargetPlatform.toString()}");
      
      // Check if running on macOS
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        results['isMacOS'] = true;
        messages.add("Running on macOS");
        
        // Check if the GoogleService-Info.plist exists
        final plistPath = '/Users/waqaskhan/ahmed_taxi_clean/macos/Runner/GoogleService-Info.plist';
        final plistExists = await File(plistPath).exists();
        results['macOS_plistExists'] = plistExists;
        messages.add("GoogleService-Info.plist exists: $plistExists");
        
        if (plistExists) {
          messages.add("✅ macOS Firebase configuration file found");
        } else {
          messages.add("❌ macOS Firebase configuration file not found at: $plistPath");
        }
      }
      
      // Check Android flavor-specific config
      if (defaultTargetPlatform == TargetPlatform.android) {
        final riderConfigPath = '/Users/waqaskhan/ahmed_taxi_clean/android/app/src/rider/google-services.json';
        final driverConfigPath = '/Users/waqaskhan/ahmed_taxi_clean/android/app/src/driver/google-services.json';
        final defaultConfigPath = '/Users/waqaskhan/ahmed_taxi_clean/android/app/google-services.json';
        
        final riderConfigExists = await File(riderConfigPath).exists();
        final driverConfigExists = await File(driverConfigPath).exists();
        final defaultConfigExists = await File(defaultConfigPath).exists();
        
        results['android_riderConfigExists'] = riderConfigExists;
        results['android_driverConfigExists'] = driverConfigExists;
        results['android_defaultConfigExists'] = defaultConfigExists;
        
        messages.add("Rider config exists: $riderConfigExists");
        messages.add("Driver config exists: $driverConfigExists");
        messages.add("Default config exists: $defaultConfigExists");
      }
      
      // Check Firebase Core initialization
      messages.add("Checking Firebase Core initialization...");
      try {
        FirebaseApp app = Firebase.app();
        isInitialized = true;
        messages.add("✅ Firebase Core initialized: ${app.name}");
        results['firebaseInitialized'] = true;
        results['firebaseAppName'] = app.name;
        
        // Check app flavor
        final appFlavor = defaultTargetPlatform == TargetPlatform.android
            ? app.options.androidClientId?.contains('rider') == true ? 'rider' : 'driver'
            : 'unknown';
        results['detectedFlavor'] = appFlavor;
        messages.add("Detected app flavor: $appFlavor");
        
        results['firebaseOptions'] = {
          'projectId': app.options.projectId,
          'appId': app.options.appId,
          'apiKey': '***REDACTED***', // Don't log actual API key
        };
        messages.add("Project ID: ${app.options.projectId}");
        messages.add("App ID: ${app.options.appId}");
      } catch (e) {
        isInitialized = false;
        messages.add("❌ Firebase Core not initialized: ${e.toString()}");
        results['firebaseInitialized'] = false;
        results['firebaseInitError'] = e.toString();
        error = "Firebase not initialized: ${e.toString()}";
      }

      // Check Auth
      if (isInitialized) {
        messages.add("Checking Firebase Auth...");
        try {
          FirebaseAuth auth = FirebaseAuth.instance;
          isAuthInitialized = true;
          results['firebaseAuthAvailable'] = true;
          messages.add("✅ Firebase Auth initialized");
          
          User? user = auth.currentUser;
          if (user != null) {
            currentUserId = user.uid;
            results['currentUser'] = currentUserId;
            messages.add("✅ User signed in: ${user.uid}");
            
            // Try to get user role from claims
            try {
              IdTokenResult tokenResult = await user.getIdTokenResult();
              userRole = tokenResult.claims?['role'] as String?;
              if (userRole != null) {
                messages.add("✅ User role from claims: $userRole");
                results['userRole'] = userRole;
              } else {
                messages.add("⚠️ No role found in user claims");
                // Try to get role from user document
                try {
                  var userDoc = await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .get();
                  if (userDoc.exists) {
                    userRole = userDoc.data()?['role'] as String?;
                    if (userRole != null) {
                      messages.add("✅ User role from Firestore: $userRole");
                      results['userRole'] = userRole;
                    } else {
                      messages.add("⚠️ No role found in user document");
                    }
                  } else {
                    messages.add("⚠️ User document not found in Firestore");
                  }
                } catch (e) {
                  messages.add("⚠️ Error getting user document: ${e.toString()}");
                }
              }
            } catch (e) {
              messages.add("⚠️ Error getting user claims: ${e.toString()}");
            }
          } else {
            messages.add("⚠️ No user signed in");
            results['currentUser'] = 'No user signed in';
          }
        } catch (e) {
          isAuthInitialized = false;
          messages.add("❌ Firebase Auth error: ${e.toString()}");
          results['firebaseAuthAvailable'] = false;
          results['firebaseAuthError'] = e.toString();
        }
      }

      // Check Firestore
      if (isInitialized) {
        messages.add("Checking Firestore...");
        try {
          FirebaseFirestore firestore = FirebaseFirestore.instance;
          isFirestoreInitialized = true;
          results['firestoreInitialized'] = true;
          messages.add("✅ Firestore initialized");
          
          // Test a simple read operation
          if (currentUserId != null) {
            try {
              await firestore.collection('users').doc(currentUserId).get();
              messages.add("✅ Firestore read test succeeded");
              results['firestoreReadTest'] = 'success';
            } catch (e) {
              messages.add("⚠️ Firestore read test failed: ${e.toString()}");
              results['firestoreReadTest'] = 'failed';
              results['firestoreReadError'] = e.toString();
            }
          }
        } catch (e) {
          isFirestoreInitialized = false;
          messages.add("❌ Firestore error: ${e.toString()}");
          results['firestoreInitialized'] = false;
          results['firestoreError'] = e.toString();
        }
      }

      // Check Realtime Database
      if (isInitialized) {
        messages.add("Checking Realtime Database...");
        try {
          FirebaseDatabase database = FirebaseDatabase.instance;
          isRealtimeDBInitialized = true;
          results['realtimeDBInitialized'] = true;
          messages.add("✅ Realtime Database initialized");
          
          // Get database URL
          String? databaseURL = database.app.options.databaseURL;
          if (databaseURL != null && databaseURL.isNotEmpty) {
            messages.add("✅ Database URL: $databaseURL");
            results['databaseURL'] = databaseURL;
          } else {
            messages.add("⚠️ No database URL configured");
            results['databaseURL'] = null;
          }
        } catch (e) {
          isRealtimeDBInitialized = false;
          messages.add("❌ Realtime Database error: ${e.toString()}");
          results['realtimeDBInitialized'] = false;
          results['realtimeDBError'] = e.toString();
        }
      }
      
      // Check subscription to relevant paths based on role
      if (isInitialized && isFirestoreInitialized && currentUserId != null && userRole != null) {
        messages.add("Checking role-specific collections...");
        
        if (userRole == 'rider') {
          try {
            // Check ride requests collection
            var rideRequestsQuery = await FirebaseFirestore.instance
                .collection('rideRequests')
                .where('riderId', isEqualTo: currentUserId)
                .limit(1)
                .get();
            
            results['riderRideRequestsFound'] = rideRequestsQuery.docs.isNotEmpty;
            messages.add("Rider ride requests found: ${rideRequestsQuery.docs.isNotEmpty}");
            
            if (rideRequestsQuery.docs.isNotEmpty) {
              messages.add("✅ Found rider's ride requests");
            } else {
              messages.add("⚠️ No ride requests found for this rider");
            }
          } catch (e) {
            messages.add("❌ Error checking rider collections: ${e.toString()}");
            results['riderCollectionsError'] = e.toString();
          }
        } else if (userRole == 'driver') {
          try {
            // Check driver availability
            var driverDoc = await FirebaseFirestore.instance
                .collection('driversAvailable')
                .doc(currentUserId)
                .get();
            
            results['driverAvailabilityDocExists'] = driverDoc.exists;
            messages.add("Driver availability document exists: ${driverDoc.exists}");
            
            if (driverDoc.exists) {
              messages.add("✅ Found driver's availability document");
            } else {
              messages.add("⚠️ No availability document found for this driver");
            }
            
            // Check assigned rides
            var assignedRidesQuery = await FirebaseFirestore.instance
                .collection('rideRequests')
                .where('driverId', isEqualTo: currentUserId)
                .limit(1)
                .get();
            
            results['driverAssignedRidesFound'] = assignedRidesQuery.docs.isNotEmpty;
            messages.add("Driver assigned rides found: ${assignedRidesQuery.docs.isNotEmpty}");
            
            if (assignedRidesQuery.docs.isNotEmpty) {
              messages.add("✅ Found rides assigned to this driver");
            } else {
              messages.add("⚠️ No assigned rides found for this driver");
            }
          } catch (e) {
            messages.add("❌ Error checking driver collections: ${e.toString()}");
            results['driverCollectionsError'] = e.toString();
          }
        }
      }

      // Check Firestore collections for ride requests/responses
      if (isFirestoreInitialized) {
        messages.add("Checking Firestore collections for ride functionality...");
        
        try {
          // Check if 'rides' collection exists and is accessible
          final ridesQuery = await FirebaseFirestore.instance.collection('rides').limit(1).get();
          results['ridesCollectionAccessible'] = true;
          messages.add("✅ 'rides' collection is accessible");
          
          // Check for any active ride requests
          final activeRidesQuery = await FirebaseFirestore.instance
              .collection('rides')
              .where('status', isEqualTo: 'requested')
              .get();
          
          final activeRidesCount = activeRidesQuery.docs.length;
          results['activeRideRequestsCount'] = activeRidesCount;
          messages.add("Found $activeRidesCount active ride requests");
          
          // Check for driversOnline collection
          final driversOnlineQuery = await FirebaseFirestore.instance.collection('driversOnline').limit(1).get();
          results['driversOnlineCollectionAccessible'] = true;
          results['onlineDriversCount'] = driversOnlineQuery.docs.length;
          messages.add("✅ 'driversOnline' collection is accessible");
          messages.add("Found ${driversOnlineQuery.docs.length} online drivers");
          
          // Check role-specific access
          if (userRole == 'driver') {
            messages.add("Testing driver-specific Firestore access:");
            
            // Test updating driver online status
            try {
              await FirebaseFirestore.instance.collection('driversOnline').doc(currentUserId).set({
                'isOnline': true,
                'lastUpdated': FieldValue.serverTimestamp(),
                'testField': 'debugger_test',
              }, SetOptions(merge: true));
              
              results['driverCanUpdateStatus'] = true;
              messages.add("✅ Driver can update online status");
            } catch (e) {
              results['driverCanUpdateStatus'] = false;
              messages.add("❌ Driver cannot update online status: $e");
            }
          }
          
          if (userRole == 'rider') {
            messages.add("Testing rider-specific Firestore access:");
            
            // Test creating a temporary ride request
            try {
              // Create a temporary diagnostic document
              final docRef = await FirebaseFirestore.instance.collection('diagnostics').add({
                'riderId': currentUserId,
                'testType': 'rider_permissions_check',
                'timestamp': FieldValue.serverTimestamp(),
              });
              
              // Immediately delete it
              await docRef.delete();
              
              results['riderCanCreateDocuments'] = true;
              messages.add("✅ Rider can create Firestore documents");
            } catch (e) {
              results['riderCanCreateDocuments'] = false;
              messages.add("❌ Rider cannot create Firestore documents: $e");
            }
          }
        } catch (e) {
          results['firestoreCollectionsError'] = e.toString();
          messages.add("❌ Error checking Firestore collections: $e");
        }
      }
    } catch (e) {
      messages.add("❌ General Firebase diagnostics error: ${e.toString()}");
      results['generalError'] = e.toString();
      error = e.toString();
    }
    
    AppLogger.info('Firebase diagnostics completed', tag: 'FirebaseDebugger');
    
    return FirebaseDebugResult(
      isInitialized: isInitialized,
      isAuthInitialized: isAuthInitialized,
      isFirestoreInitialized: isFirestoreInitialized,
      isRealtimeDBInitialized: isRealtimeDBInitialized,
      currentUserId: currentUserId,
      userRole: userRole,
      diagnosticMessages: messages,
      diagnosticData: results,
      error: error,
    );
  }
}
