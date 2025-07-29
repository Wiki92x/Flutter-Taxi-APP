import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/app_logger_fixed.dart';
import 'dart:io';

class AuthService {
  // Use different URLs based on platform
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000'; // Android emulator host mapping
    } else {
      return 'http://localhost:3000'; // iOS Simulator, macOS, web
    }
  }
  
  Future<Map<String, dynamic>?> login(String emailOrPhone, String password) async {
    try {
      AppLogger.enter('login', tag: 'AuthService');
      AppLogger.info('Attempting login with email/phone: $emailOrPhone', tag: 'AuthService');
      
      AppLogger.networkRequest('$baseUrl/auth/login', 'POST', tag: 'AuthService');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'emailOrPhone': emailOrPhone,
          'password': password,
        }),
      );

      AppLogger.networkResponse('$baseUrl/auth/login', response.statusCode, tag: 'AuthService');
      AppLogger.debug('Login response body: ${response.body}', tag: 'AuthService');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        // Backend returns different format for login response
        final userData = {
          'id': data['userId'],
          'role': data['role'],
        };
        
        // Save user data to local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_token', data['accessToken'] ?? '');
        await prefs.setString('user_id', data['userId']);
        await prefs.setString('user_role', data['role']);
        await prefs.setString('user_data', json.encode(userData));
        
        AppLogger.info('User successfully logged in: ${data['userId']} (${data['role']})', tag: 'AuthService');
        AppLogger.exit('login', tag: 'AuthService');
        return userData;
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Login failed';
        AppLogger.error('Login failed with status: ${response.statusCode}', tag: 'AuthService');
        throw Exception('Login failed: $errorMessage');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Login error', tag: 'AuthService', error: e, stackTrace: stackTrace);
      rethrow; // Re-throw to let the UI handle it
    }
  }

  Future<Map<String, dynamic>?> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    try {
      AppLogger.enter('register', tag: 'AuthService');
      AppLogger.info('Attempting registration with email: $email, name: $name, phone: $phone, role: $role', tag: 'AuthService');
      
      // Format phone number to ensure it meets API requirements
      String formattedPhone = _formatPhoneNumber(phone);
      AppLogger.debug('Formatted phone number: $formattedPhone', tag: 'AuthService');
      
      // Log the complete registration request for debugging
      final requestBody = {
        'name': name,
        'email': email,
        'password': password,
        'phone': formattedPhone,
        'role': role,
      };
      AppLogger.debug('Registration request body: ${json.encode(requestBody)}', tag: 'AuthService');
      
      // DEBUG - Print request details to console for direct inspection
      print('🔍 DEBUG - REGISTRATION REQUEST:');
      print('🔍 URL: $baseUrl/auth/register');
      print('🔍 HEADERS: ${{'Content-Type': 'application/json'}}');
      print('🔍 BODY: ${json.encode(requestBody)}');
      
      AppLogger.networkRequest('$baseUrl/auth/register', 'POST', tag: 'AuthService');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      // DEBUG - Print response details to console for direct inspection
      print('🔍 DEBUG - REGISTRATION RESPONSE:');
      print('🔍 STATUS: ${response.statusCode}');
      print('🔍 BODY: ${response.body}');
      
      AppLogger.networkResponse('$baseUrl/auth/register', response.statusCode, tag: 'AuthService');
      AppLogger.debug('Registration response body: ${response.body}', tag: 'AuthService');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        AppLogger.info('Registration successful! Processing response data', tag: 'AuthService');
        
        // Registration response only contains accessToken
        // We need to extract user info from the JWT token or make another API call
        // For now, we'll decode the JWT to get user info
        String? userId;
        String? userRole;
        
        try {
          final accessToken = data['accessToken'];
          if (accessToken != null) {
            AppLogger.debug('Decoding JWT token', tag: 'AuthService');
            // Decode JWT payload (this is a simple base64 decode)
            final parts = accessToken.split('.');
            if (parts.length == 3) {
              final payload = parts[1];
              // Add padding if needed
              String normalizedPayload = payload;
              while (normalizedPayload.length % 4 != 0) {
                normalizedPayload += '=';
              }
              final decoded = utf8.decode(base64.decode(normalizedPayload));
              final tokenData = json.decode(decoded);
              userId = tokenData['sub'];
              userRole = tokenData['role'];
              AppLogger.debug('Successfully decoded JWT: userId=$userId, role=$userRole', tag: 'AuthService');
            }
          }
        } catch (e, stackTrace) {
          AppLogger.error('Failed to decode JWT', tag: 'AuthService', error: e, stackTrace: stackTrace);
        }
        
        // Fallback to provided role if JWT decode fails
        userId ??= 'unknown';
        userRole ??= role;
        
        final userData = {
          'id': userId,
          'role': userRole,
        };
        
        // Save user data to local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_token', data['accessToken'] ?? '');
        await prefs.setString('user_id', userId);
        await prefs.setString('user_role', userRole);
        await prefs.setString('user_data', json.encode(userData));
        
        AppLogger.info('User successfully registered: $userId ($userRole)', tag: 'AuthService');
        AppLogger.exit('register', tag: 'AuthService');
        return userData;
      } else {
        // Handle specific error messages from backend
        String errorMessage;
        
        try {
          final errorData = json.decode(response.body);
          
          // Check for specific validation errors
          if (errorData['message'] is List && errorData['message'].isNotEmpty) {
            // Handle validation error arrays (like phone validation errors)
            errorMessage = errorData['message'].join(', ');
            AppLogger.warning('Validation errors: $errorMessage', tag: 'AuthService');
          } else if (errorData['message'] is String) {
            errorMessage = errorData['message'];
          } else {
            errorMessage = 'Registration failed';
          }
          
          // Special handling for common errors with more specific guidance
          if (errorMessage.toLowerCase().contains('user already exists') || 
              response.statusCode == 401 && errorMessage.toLowerCase().contains('already exists')) {
            // Backend is incorrectly using 401 for existing users
            errorMessage = 'A user with this email or phone number already exists';
            AppLogger.debug('User exists error detected: $errorMessage', tag: 'AuthService');
          } else if (errorMessage.toLowerCase().contains('phone')) {
            errorMessage = 'Invalid phone number format. Please use international format with country code (e.g., +12345678901)';
            AppLogger.debug('Phone validation error detected, providing user guidance', tag: 'AuthService');
          } else if (errorMessage.toLowerCase().contains('email') && errorMessage.toLowerCase().contains('exist')) {
            errorMessage = 'This email is already registered';
          } else if (response.statusCode == 409 || response.statusCode == 401) {
            errorMessage = 'A user with this email or phone number already exists';
          } else if (response.statusCode == 400 && errorMessage.contains('validation')) {
            // Attempt to extract detailed validation errors
            errorMessage = 'Invalid input: ' + errorMessage;
          } else if (response.statusCode >= 500) {
            errorMessage = 'Server error. Please try again later.';
          }
        } catch (e) {
          // If we can't parse the error message, provide a generic one based on status code
          if (response.statusCode == 409 || response.statusCode == 401) {
            errorMessage = 'A user with this email or phone number already exists';
          } else if (response.statusCode == 400) {
            errorMessage = 'Invalid registration information';
          } else {
            errorMessage = 'Registration failed with status code: ${response.statusCode}';
          }
        }
        
        AppLogger.error('Registration failed with status: ${response.statusCode}, error: $errorMessage', tag: 'AuthService');
        throw Exception(errorMessage);
      }
    } catch (e, stackTrace) {
      AppLogger.error('Registration error', tag: 'AuthService', error: e, stackTrace: stackTrace);
      rethrow; // Re-throw to let the UI handle it
    }
  }

  Future<void> logout() async {
    try {
      AppLogger.enter('logout', tag: 'AuthService');
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      AppLogger.info('User logged out, preferences cleared', tag: 'AuthService');
      AppLogger.exit('logout', tag: 'AuthService');
    } catch (e, stackTrace) {
      AppLogger.error('Logout error', tag: 'AuthService', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      AppLogger.enter('getCurrentUser', tag: 'AuthService');
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');
      if (userData != null) {
        final decodedData = json.decode(userData);
        AppLogger.debug('Found user data: id=${decodedData['id']}, role=${decodedData['role']}', tag: 'AuthService');
        AppLogger.exit('getCurrentUser', tag: 'AuthService');
        return decodedData;
      } else {
        AppLogger.debug('No user data found in preferences', tag: 'AuthService');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Get current user error', tag: 'AuthService', error: e, stackTrace: stackTrace);
    }
    AppLogger.exit('getCurrentUser', tag: 'AuthService');
    return null;
  }

  Future<bool> isLoggedIn() async {
    try {
      AppLogger.enter('isLoggedIn', tag: 'AuthService');
      final prefs = await SharedPreferences.getInstance();
      final hasToken = prefs.getString('user_token') != null;
      AppLogger.debug('User login status: ${hasToken ? 'Logged In' : 'Not Logged In'}', tag: 'AuthService');
      AppLogger.exit('isLoggedIn', tag: 'AuthService');
      return hasToken;
    } catch (e, stackTrace) {
      AppLogger.error('Error checking login status', tag: 'AuthService', error: e, stackTrace: stackTrace);
      return false;
    }
  }

  Future<String?> getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      AppLogger.debug('Retrieved userId: $userId', tag: 'AuthService');
      return userId;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting user ID', tag: 'AuthService', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  Future<String?> getUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userRole = prefs.getString('user_role');
      AppLogger.debug('Retrieved userRole: $userRole', tag: 'AuthService');
      return userRole;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting user role', tag: 'AuthService', error: e, stackTrace: stackTrace);
      return null;
    }
  }
  
  // Helper method to format phone number for API requirements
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
      AppLogger.warning('Phone number may be too short: $cleanedPhone (length: ${cleanedPhone.length})', tag: 'AuthService');
    }
    
    AppLogger.debug('Formatted phone number: $cleanedPhone', tag: 'AuthService');
    return cleanedPhone;
  }
}
