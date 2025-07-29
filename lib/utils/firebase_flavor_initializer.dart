// lib/utils/firebase_flavor_initializer.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../config/app_config.dart';
import '../utils/app_logger_fixed.dart';

/// A utility class to initialize Firebase for different flavors
class FirebaseFlavorInitializer {
  /// Initialize Firebase with flavor-specific options
  static Future<bool> initialize() async {
    AppLogger.info('Starting Firebase initialization for ${AppConfig.appFlavor} flavor', 
      tag: 'FirebaseFlavorInit');
    
    try {
      // Check if already initialized - wrap in try/catch to prevent any errors
      try {
        Firebase.app();
        AppLogger.info('Firebase already initialized', tag: 'FirebaseFlavorInit');
        
        // Verify Firebase project ID is correct
        try {
          final String projectId = Firebase.app().options.projectId;
          AppLogger.info('Current Firebase project ID: $projectId', tag: 'FirebaseFlavorInit');
        } catch (optionsError) {
          AppLogger.error('Error getting Firebase project ID', 
            tag: 'FirebaseFlavorInit', error: optionsError);
          // Continue despite error
        }
        
        // Check if we can access Firestore
        try {
          final testDoc = await FirebaseFirestore.instance.collection('diagnostics')
              .add({'timestamp': FieldValue.serverTimestamp(), 'test': 'init_check'});
          await testDoc.delete();
          AppLogger.info('Firestore write/delete test successful', tag: 'FirebaseFlavorInit');
        } catch (firestoreError) {
          AppLogger.error('Firestore check failed despite Firebase being initialized', 
            tag: 'FirebaseFlavorInit', error: firestoreError);
          // Continue as Firebase core is initialized even if Firestore has issues
        }
        return true;
      } catch (e) {
        AppLogger.info('Firebase not yet initialized: $e', tag: 'FirebaseFlavorInit');
        // Not initialized yet, continue with initialization
      }
      
      // Initialize with flavor-specific options from firebase_options.dart
      // The flavor-specific google-services.json will be picked up automatically
      // by the Android build system based on the product flavor
      AppLogger.info('Using Firebase options for ${AppConfig.appFlavor} flavor on ${DefaultFirebaseOptions.currentPlatform}', 
        tag: 'FirebaseFlavorInit');
      
      // Make sure we have valid Firebase options before proceeding
      try {
        AppLogger.info('Validating Firebase options...', tag: 'FirebaseFlavorInit');
        
        // Use flavor-specific options
        final options = DefaultFirebaseOptions.getFlavorOptions(AppConfig.appFlavor);
        
        AppLogger.info('Firebase options apiKey: ${options.apiKey != null ? "provided" : "missing"}', 
          tag: 'FirebaseFlavorInit');
        AppLogger.info('Firebase options appId: ${options.appId != null ? "provided" : "missing"}', 
          tag: 'FirebaseFlavorInit');
        AppLogger.info('Firebase options projectId: ${options.projectId != null ? "provided" : "missing"}', 
          tag: 'FirebaseFlavorInit');
        AppLogger.info('Firebase options appId value: ${options.appId}', 
          tag: 'FirebaseFlavorInit');
        
        final FirebaseApp app = await Firebase.initializeApp(
          options: options,
        );
      
        // Print detailed debug info about the initialized app
        AppLogger.info('Firebase app name: ${app.name}', tag: 'FirebaseFlavorInit');
        AppLogger.info('Firebase project ID: ${app.options.projectId}', tag: 'FirebaseFlavorInit');
        AppLogger.info('Firebase app ID: ${app.options.appId}', tag: 'FirebaseFlavorInit');
      } catch (optionsError) {
        AppLogger.error('Error initializing Firebase with provided options', 
          tag: 'FirebaseFlavorInit', error: optionsError);
        // Re-throw to be caught by outer try-catch
        throw optionsError;
      }
      
      // Try to perform a quick Firestore operation to verify it's working
      try {
        final testDoc = await FirebaseFirestore.instance.collection('diagnostics')
            .add({'timestamp': FieldValue.serverTimestamp(), 'test': 'init_check'});
        await testDoc.delete();
        AppLogger.info('Firestore write/delete test successful', tag: 'FirebaseFlavorInit');
      } catch (firestoreError) {
        AppLogger.error('Firestore check failed after Firebase initialization', 
          tag: 'FirebaseFlavorInit', error: firestoreError);
        // Continue anyway as Firebase core is initialized even if Firestore has issues
      }
      
      AppLogger.info('Firebase initialized successfully for ${AppConfig.appFlavor} flavor', 
        tag: 'FirebaseFlavorInit');
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Firebase initialization failed', 
        tag: 'FirebaseFlavorInit', 
        error: e, 
        stackTrace: stackTrace);
      
      // Handle specific error types
      if (e.toString().contains('PlatformException')) {
        AppLogger.error('PlatformException detected. This could be due to missing or incorrect google-services.json', 
          tag: 'FirebaseFlavorInit');
      } else if (e.toString().contains('options')) {
        AppLogger.error('Firebase options error. Check firebase_options.dart is correctly generated', 
          tag: 'FirebaseFlavorInit');
      }
      
      // Return false but don't crash the app
      return false;
    }
  }
  
  /// Returns the Firebase project ID for the current flavor
  static String getProjectId() {
    try {
      return DefaultFirebaseOptions.getFlavorOptions(AppConfig.appFlavor).projectId;
    } catch (e) {
      // Fallback to current platform
      return DefaultFirebaseOptions.currentPlatform.projectId;
    }
  }
  
  /// Returns the package name based on the current flavor
  static String getPackageName() {
    switch (AppConfig.appFlavor) {
      case 'rider':
        return 'com.ahmadtaxi.rider';
      case 'driver':
        return 'com.ahmadtaxi.driver';
      default:
        return 'com.ahmed.taxiapp';
    }
  }
}
