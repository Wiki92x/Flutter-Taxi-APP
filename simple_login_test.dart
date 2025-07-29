import 'package:flutter/material.dart';
import 'features/auth/services/auth_service.dart';
import 'utils/app_logger_fixed.dart';

void main() {
  runApp(SimpleLoginTestApp());
}

class SimpleLoginTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Login Test',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SimpleLoginTestScreen(),
    );
  }
}

class SimpleLoginTestScreen extends StatefulWidget {
  @override
  _SimpleLoginTestScreenState createState() => _SimpleLoginTestScreenState();
}

class _SimpleLoginTestScreenState extends State<SimpleLoginTestScreen> {
  String status = 'Ready to test login';
  String details = '';
  bool isLoading = false;
  
  Future<void> testLogin() async {
    setState(() {
      isLoading = true;
      status = 'Testing login...';
      details = '';
    });
    
    try {
      AppLogger.info('Starting login test', tag: 'LoginTest');
      
      final authService = AuthService();
      final user = await authService.login(
        'flutter.rider@test.com',
        'TestPass123!',
      );
      
      if (user != null) {
        setState(() {
          status = '✅ Login successful!';
          details = '''
User Data Received:
- ID: ${user['id']}
- Role: ${user['role']}

Login test completed successfully.
The AuthService.login() method worked correctly.
''';
        });
        AppLogger.info('Login test successful: ${user}', tag: 'LoginTest');
      } else {
        setState(() {
          status = '❌ Login returned null';
          details = 'AuthService.login() returned null instead of user data.';
        });
        AppLogger.warning('Login returned null user', tag: 'LoginTest');
      }
    } catch (e, stackTrace) {
      setState(() {
        status = '❌ Login failed with exception';
        details = '''
Exception Details:
Type: ${e.runtimeType}
Message: ${e.toString()}

Stack Trace:
${stackTrace.toString()}
''';
      });
      AppLogger.error('Login test failed', tag: 'LoginTest', error: e, stackTrace: stackTrace);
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
        title: Text('Simple Login Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AuthService Login Test',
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
              onPressed: isLoading ? null : testLogin,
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
                : Text('Test AuthService Login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Test Details:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'Email: flutter.rider@test.com',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              'Password: TestPass123!',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            SizedBox(height: 20),
            if (details.isNotEmpty)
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
                      details,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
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
