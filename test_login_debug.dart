import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print('🔍 Testing login with exact same credentials as Flutter app...');
  
  try {
    final response = await http.post(
      Uri.parse('http://localhost:3000/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'emailOrPhone': 'flutter.rider@test.com',
        'password': 'TestPass123!'
      }),
    );
    
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('Response Headers: ${response.headers}');
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      print('✅ Login successful!');
      print('User ID: ${data['userId']}');
      print('Role: ${data['role']}');
      print('Token exists: ${data['accessToken'] != null}');
      
      // Test the exact same format as AuthService expects
      final userData = {
        'id': data['userId'],
        'role': data['role'],
      };
      print('User data that would be returned: ${json.encode(userData)}');
    } else {
      print('❌ Login failed');
    }
    
  } catch (e) {
    print('❌ Error: $e');
  }
}
