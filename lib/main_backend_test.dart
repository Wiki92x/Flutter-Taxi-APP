import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(BackendTestApp());
}

class BackendTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Backend Connection Test',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: BackendTestScreen(),
    );
  }
}

class BackendTestScreen extends StatefulWidget {
  @override
  _BackendTestScreenState createState() => _BackendTestScreenState();
}

class _BackendTestScreenState extends State<BackendTestScreen> {
  String status = 'Ready to test';
  String response = '';
  bool isLoading = false;
  
  Future<void> testBackendConnection() async {
    setState(() {
      isLoading = true;
      status = 'Testing backend connection...';
      response = '';
    });
    
    try {
      // Test health endpoint
      final healthResponse = await http.get(
        Uri.parse('http://localhost:3000/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 10));
      
      if (healthResponse.statusCode == 200) {
        final healthData = json.decode(healthResponse.body);
        setState(() {
          status = '✅ Backend connection successful!';
          response = '''
Health Check Response:
Status: ${healthData['status']}
Message: ${healthData['message']}
Database: ${healthData['database']}
Environment: ${healthData['environment']}
Timestamp: ${healthData['timestamp']}
''';
        });
        
        // Test authentication endpoint
        await testAuth();
        
      } else {
        setState(() {
          status = '❌ Backend connection failed';
          response = 'HTTP ${healthResponse.statusCode}: ${healthResponse.body}';
        });
      }
    } catch (e) {
      setState(() {
        status = '❌ Connection error';
        response = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  
  Future<void> testAuth() async {
    try {
      // Test login with our main rider test account
      final loginResponse = await http.post(
        Uri.parse('http://localhost:3000/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'emailOrPhone': 'flutter.rider@test.com',
          'password': 'TestPass123!'
        }),
      ).timeout(Duration(seconds: 10));
      
      setState(() {
        response += '''

Authentication Test:
Status Code: ${loginResponse.statusCode}
''';
        
        if (loginResponse.statusCode == 200 || loginResponse.statusCode == 201) {
          final authData = json.decode(loginResponse.body);
          response += '''✅ Login successful!
User ID: ${authData['userId']}
Role: ${authData['role']}
Token received: ${authData['accessToken'] != null ? 'Yes' : 'No'}
''';
        } else {
          response += '''❌ Login failed
Response: ${loginResponse.body}
''';
        }
      });
    } catch (e) {
      setState(() {
        response += '''

❌ Auth test error: $e
''';
      });
    }
  }
  
  Future<void> showAvailableAccounts() async {
    setState(() {
      isLoading = true;
      status = 'Fetching available accounts...';
      response = '';
    });
    
    try {
      final usersResponse = await http.get(
        Uri.parse('http://localhost:3000/debug/users'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 10));
      
      if (usersResponse.statusCode == 200) {
        final data = json.decode(usersResponse.body);
        final users = data['users'] as List;
        
        setState(() {
          status = '✅ Available test accounts';
          response = '''
Available Test Accounts (Total: ${data['count']}):

RIDERS:
${users.where((u) => u['role'] == 'rider').map((u) => '- ${u['name']} (${u['email']}) - ID: ${u['id']}').join('\n')}

DRIVERS:
${users.where((u) => u['role'] == 'driver').map((u) => '- ${u['name']} (${u['email']}) - ID: ${u['id']}').join('\n')}

Default Password for all accounts: TestPass123!

Recommended Rider Account for Testing:
- Email: flutter.rider@test.com
- Password: TestPass123!
- ID: 115e022c-05de-404d-89bb-933db8b141c2
''';
        });
      } else {
        setState(() {
          status = '❌ Failed to fetch accounts';
          response = 'HTTP ${usersResponse.statusCode}: ${usersResponse.body}';
        });
      }
    } catch (e) {
      setState(() {
        status = '❌ Error fetching accounts';
        response = 'Error: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Backend Connection Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ahmed Taxi Backend Test',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Status: $status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: status.contains('✅') ? Colors.green : 
                       status.contains('❌') ? Colors.red : Colors.blue,
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : testBackendConnection,
              child: isLoading 
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Testing...'),
                    ],
                  )
                : Text('Test Backend Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: isLoading ? null : showAvailableAccounts,
              child: Text('Show Available Test Accounts'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : showAvailableAccounts,
              child: isLoading 
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 8),
                      Text('Fetching...'),
                    ],
                  )
                : Text('Show Available Test Accounts'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            SizedBox(height: 20),
            if (response.isNotEmpty)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      response,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
