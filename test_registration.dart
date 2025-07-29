import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  const String baseUrl = 'http://localhost:3000';
  
  // Test Registration
  final registrationData = {
    'name': 'Test Driver',
    'email': 'testdriver${DateTime.now().millisecondsSinceEpoch}@example.com',
    'password': 'Password123!',
    'phone': '+12345678901',
    'role': 'driver',
  };
  
  print('🔍 Testing registration with data:');
  print(json.encode(registrationData));
  
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(registrationData),
    );
    
    print('🔍 Registration response status code: ${response.statusCode}');
    print('🔍 Registration response body: ${response.body}');
    
    if (response.statusCode == 201) {
      final responseData = json.decode(response.body);
      final accessToken = responseData['accessToken'];
      
      // Test JWT token
      if (accessToken != null) {
        print('✅ Registration successful with token: ${accessToken.substring(0, 20)}...');
        
        // Now test login
        final loginData = {
          'emailOrPhone': registrationData['email'],
          'password': registrationData['password'],
        };
        
        print('🔍 Testing login with data:');
        print(json.encode(loginData));
        
        final loginResponse = await http.post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(loginData),
        );
        
        print('🔍 Login response status code: ${loginResponse.statusCode}');
        print('🔍 Login response body: ${loginResponse.body}');
      }
    } else {
      print('❌ Registration failed');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
}
