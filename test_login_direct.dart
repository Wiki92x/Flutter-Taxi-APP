import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Quick test to verify login API call works directly
Future<void> main() async {
  print('🧪 Testing direct login API call...');
  
  final baseUrl = Platform.isMacOS ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
  print('📡 Using backend URL: $baseUrl');
  
  try {
    // Test 1: Health check
    print('\n1️⃣ Testing health endpoint...');
    final healthResponse = await http.get(
      Uri.parse('$baseUrl/health'),
      headers: {'Content-Type': 'application/json'},
    ).timeout(Duration(seconds: 10));
    
    print('Health status: ${healthResponse.statusCode}');
    if (healthResponse.statusCode == 200) {
      final healthData = json.decode(healthResponse.body);
      print('✅ Health check passed: ${healthData['status']}');
    } else {
      print('❌ Health check failed: ${healthResponse.body}');
      return;
    }
    
    // Test 2: Login attempt
    print('\n2️⃣ Testing login with flutter.rider@test.com...');
    final loginResponse = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'emailOrPhone': 'flutter.rider@test.com',
        'password': 'TestPass123!'
      }),
    ).timeout(Duration(seconds: 10));
    
    print('Login status: ${loginResponse.statusCode}');
    print('Login response body: ${loginResponse.body}');
    
    if (loginResponse.statusCode == 200 || loginResponse.statusCode == 201) {
      final data = json.decode(loginResponse.body);
      print('✅ Login successful!');
      print('   User ID: ${data['userId']}');
      print('   Role: ${data['role']}');
      print('   Token: ${data['accessToken'] != null ? 'Present' : 'Missing'}');
    } else {
      print('❌ Login failed!');
      if (loginResponse.body.isNotEmpty) {
        try {
          final errorData = json.decode(loginResponse.body);
          print('   Error: ${errorData['message'] ?? 'Unknown error'}');
        } catch (e) {
          print('   Raw error: ${loginResponse.body}');
        }
      }
    }
    
    // Test 3: Test with rider.test@ahmed-taxi.com
    print('\n3️⃣ Testing login with rider.test@ahmed-taxi.com...');
    final loginResponse2 = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'emailOrPhone': 'rider.test@ahmed-taxi.com',
        'password': 'TestPass123!'
      }),
    ).timeout(Duration(seconds: 10));
    
    print('Login status: ${loginResponse2.statusCode}');
    print('Login response body: ${loginResponse2.body}');
    
    if (loginResponse2.statusCode == 200 || loginResponse2.statusCode == 201) {
      final data = json.decode(loginResponse2.body);
      print('✅ Login successful!');
      print('   User ID: ${data['userId']}');
      print('   Role: ${data['role']}');
      print('   Token: ${data['accessToken'] != null ? 'Present' : 'Missing'}');
    } else {
      print('❌ Login failed!');
      if (loginResponse2.body.isNotEmpty) {
        try {
          final errorData = json.decode(loginResponse2.body);
          print('   Error: ${errorData['message'] ?? 'Unknown error'}');
        } catch (e) {
          print('   Raw error: ${loginResponse2.body}');
        }
      }
    }
    
  } catch (e, stackTrace) {
    print('❌ Network error: $e');
    print('Stack trace: $stackTrace');
  }
  
  print('\n🏁 Test completed!');
}
