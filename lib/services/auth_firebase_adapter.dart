// lib/services/auth_firebase_adapter.dart
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/app_logger_fixed.dart';
import 'firebase_service.dart';
import '../utils/firebase_flavor_initializer.dart'; // Use the correct initializer
import 'package:shared_preferences/shared_preferences.dart';

/// Adapter class that provides the same interface as the original AuthService
/// but uses Firebase authentication under the hood
class AuthFirebaseAdapter {
  final FirebaseService _firebaseService = FirebaseService();
  bool _initialized = false;
  
  /// Ensures Firebase is initialized before performing any operations
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      // Initialize Firebase app
      _initialized = await FirebaseFlavorInitializer.initialize();
      if (!_initialized) {
        AppLogger.warning('Firebase app initialization failed', tag: 'AuthFirebaseAdapter');
      }
      
      // Initialize Firebase service
      try {
        await _firebaseService.initialize();
        AppLogger.info('Firebase service initialized successfully', tag: 'AuthFirebaseAdapter');
      } catch (e, stackTrace) {
        AppLogger.error('Firebase service initialization failed', 
          tag: 'AuthFirebaseAdapter', error: e, stackTrace: stackTrace);
        _initialized = false;
        rethrow;
      }
    }
  }
  
  /// Handles login with either email or phone
  Future<Map<String, dynamic>?> login(String emailOrPhone, String password) async {
    try {
      await _ensureInitialized();
      AppLogger.enter('login', tag: 'AuthFirebaseAdapter');
      AppLogger.info('Attempting login with Firebase: $emailOrPhone', tag: 'AuthFirebaseAdapter');
      
      // Determine if input is email or phone
      bool isEmail = emailOrPhone.contains('@');
      
      UserCredential userCredential;
      
      if (isEmail) {
        // Login with email/password
        userCredential = await _firebaseService.signInWithEmailAndPassword(
          email: emailOrPhone,
          password: password,
        );
      } else {
        // For phone auth, you'd typically use a separate flow with verification
        // But for compatibility with existing code, we'll throw an exception
        throw Exception('Phone login requires verification flow. Use email login instead.');
      }
      
      if (userCredential.user != null) {
        // Get user role
        final userRole = await _firebaseService.getUserRole();
        
        // Return in the same format as original AuthService
        final userData = {
          'id': userCredential.user!.uid,
          'role': userRole ?? 'unknown',
        };
        
        AppLogger.info('User successfully logged in: ${userData['id']} (${userData['role']})', 
          tag: 'AuthFirebaseAdapter');
        AppLogger.exit('login', tag: 'AuthFirebaseAdapter');
        return userData;
      }
      
      throw Exception('Login failed: User is null');
    } on FirebaseAuthException catch (e, stackTrace) {
      String errorMessage;
      
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No user found with this email address.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password.';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address format.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      
      AppLogger.error('Login error', tag: 'AuthFirebaseAdapter', error: e, stackTrace: stackTrace);
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      AppLogger.error('Login error', tag: 'AuthFirebaseAdapter', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Register a new user
  Future<Map<String, dynamic>?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    try {
      await _ensureInitialized();
      AppLogger.enter('register', tag: 'AuthFirebaseAdapter');
      AppLogger.info('Attempting registration with Firebase: $email', tag: 'AuthFirebaseAdapter');
      
      // Format phone number to ensure it meets Firebase requirements
      String formattedPhone = _formatPhoneNumber(phone);
      AppLogger.debug('Formatted phone number: $formattedPhone', tag: 'AuthFirebaseAdapter');
      
      final userCredential = await _firebaseService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
        phone: formattedPhone,
        role: role,
      );
      
      if (userCredential.user != null) {
        // Return in the same format as original AuthService
        final userData = {
          'id': userCredential.user!.uid,
          'role': role,
        };
        
        AppLogger.info('User successfully registered: ${userData['id']} ($role)', 
          tag: 'AuthFirebaseAdapter');
        AppLogger.exit('register', tag: 'AuthFirebaseAdapter');
        return userData;
      }
      
      throw Exception('Registration failed: User is null');
    } on FirebaseAuthException catch (e, stackTrace) {
      String errorMessage;
      
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'A user with this email already exists';
          break;
        case 'invalid-email':
          errorMessage = 'Invalid email address format';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak. Please use a stronger password';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Email/password accounts are not enabled';
          break;
        default:
          errorMessage = 'Registration failed: ${e.message}';
      }
      
      AppLogger.error('Registration error', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      throw Exception(errorMessage);
    } catch (e, stackTrace) {
      AppLogger.error('Registration error', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Sign out the current user
  Future<void> logout() async {
    try {
      await _ensureInitialized();
      AppLogger.enter('logout', tag: 'AuthFirebaseAdapter');
      await _firebaseService.signOut();
      AppLogger.info('User logged out', tag: 'AuthFirebaseAdapter');
      AppLogger.exit('logout', tag: 'AuthFirebaseAdapter');
    } catch (e, stackTrace) {
      AppLogger.error('Logout error', tag: 'AuthFirebaseAdapter', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }
  
  /// Get the current user data
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      await _ensureInitialized();
      AppLogger.enter('getCurrentUser', tag: 'AuthFirebaseAdapter');
      
      if (_firebaseService.isUserSignedIn()) {
        final userId = _firebaseService.getCurrentUserId();
        final userRole = await _firebaseService.getUserRole();
        
        if (userId != null) {
          final userData = {
            'id': userId,
            'role': userRole ?? 'unknown',
          };
          
          AppLogger.debug('Found user data: id=${userData['id']}, role=${userData['role']}', 
            tag: 'AuthFirebaseAdapter');
          AppLogger.exit('getCurrentUser', tag: 'AuthFirebaseAdapter');
          return userData;
        }
      }
      
      AppLogger.debug('No user data found', tag: 'AuthFirebaseAdapter');
      AppLogger.exit('getCurrentUser', tag: 'AuthFirebaseAdapter');
      return null;
    } catch (e, stackTrace) {
      AppLogger.error('Get current user error', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      return null;
    }
  }
  
  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      await _ensureInitialized();
      AppLogger.enter('isLoggedIn', tag: 'AuthFirebaseAdapter');
      final isLoggedIn = _firebaseService.isUserSignedIn();
      AppLogger.debug('User login status: ${isLoggedIn ? 'Logged In' : 'Not Logged In'}', 
        tag: 'AuthFirebaseAdapter');
      AppLogger.exit('isLoggedIn', tag: 'AuthFirebaseAdapter');
      return isLoggedIn;
    } catch (e, stackTrace) {
      AppLogger.error('Error checking login status', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      return false;
    }
  }
  
  /// Get current user ID
  Future<String?> getUserId() async {
    try {
      await _ensureInitialized();
      final userId = _firebaseService.getCurrentUserId();
      AppLogger.debug('Retrieved userId: $userId', tag: 'AuthFirebaseAdapter');
      return userId;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting user ID', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      return null;
    }
  }
  
  /// Get current user role
  Future<String?> getUserRole() async {
    try {
      await _ensureInitialized();
      final userRole = await _firebaseService.getUserRole();
      AppLogger.debug('Retrieved userRole: $userRole', tag: 'AuthFirebaseAdapter');
      return userRole;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting user role', 
        tag: 'AuthFirebaseAdapter', 
        error: e, 
        stackTrace: stackTrace);
      return null;
    }
  }
  
  // Helper method to format phone number for Firebase requirements
  String _formatPhoneNumber(String phone) {
    // Remove any non-digit characters except for the leading '+'
    String cleanedPhone = phone.trim();
    
    // Ensure the phone number starts with a +
    if (cleanedPhone.startsWith('+')) {
      // Keep the + and remove any non-digit characters
      cleanedPhone = '+' + cleanedPhone.substring(1).replaceAll(RegExp(r'[^\d]'), '');
    } else {
      // Remove any non-digit characters
      cleanedPhone = cleanedPhone.replaceAll(RegExp(r'[^\d]'), '');
      // Add + prefix if missing
      cleanedPhone = '+' + cleanedPhone;
    }
    
    // Log warning if phone number is too short
    if (cleanedPhone.length < 11) { // +1234567890 (11 chars minimum)
      AppLogger.warning('Phone number may be too short: $cleanedPhone (length: ${cleanedPhone.length})', 
        tag: 'AuthFirebaseAdapter');
    }
    
    AppLogger.debug('Formatted phone number: $cleanedPhone', tag: 'AuthFirebaseAdapter');
    return cleanedPhone;
  }
}
