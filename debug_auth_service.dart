import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Debug version that exactly mimics what AuthService should send
Future<void> main() async {
  print('🔍 Debug: Testing exactly what AuthService sends...');
  
  final baseUrl = Platform.isMacOS ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
  print('📡 Using backend URL: $baseUrl');
  
  try {
    print('\n🧪 Testing login exactly like AuthService...');
    
    final emailOrPhone = 'flutter.rider@test.com';
    final password = 'TestPass123!';
    
    print('📤 Sending request:');
    print('   URL: $baseUrl/auth/login');
    print('   Method: POST');
    print('   Headers: {"Content-Type": "application/json"}');
    
    final requestBody = {
      'emailOrPhone': emailOrPhone,
      'password': password,
    };
    
    final jsonBody = json.encode(requestBody);
    print('   Body: $jsonBody');
    print('   Body length: ${jsonBody.length} characters');
    
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonBody,
    ).timeout(Duration(seconds: 10));
    
    print('\n📥 Response received:');
    print('   Status: ${response.statusCode}');
    print('   Headers: ${response.headers}');
    print('   Body: ${response.body}');
    print('   Body length: ${response.body.length} characters');
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      print('✅ Login successful!');
    } else {
      print('❌ Login failed with status ${response.statusCode}');
    }
    
  } catch (e, stackTrace) {
    print('❌ Error: $e');
    print('Stack trace: $stackTrace');
  }
}
