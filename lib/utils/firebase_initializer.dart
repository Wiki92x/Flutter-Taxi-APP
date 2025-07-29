import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import '../utils/app_logger_fixed.dart';

class FirebaseInitializer {
  static Future<bool> initialize() async {
    AppLogger.info('Starting Firebase initialization', tag: 'FirebaseInitializer');
    try {
      // Handle platform-specific initialization
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        try {
          await Firebase.initializeApp();
          AppLogger.info('Firebase initialized with default options on macOS', tag: 'FirebaseInitializer');
        } catch (e) {
          AppLogger.warning('Default initialization failed, trying with platform options', tag: 'FirebaseInitializer');
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        }
      } else {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      AppLogger.info('Firebase initialized successfully', tag: 'FirebaseInitializer');
      return true;
    } catch (e, stackTrace) {
      AppLogger.error('Firebase initialization failed', 
        tag: 'FirebaseInitializer', 
        error: e, 
        stackTrace: stackTrace);
      return false;
    }
  }
}
