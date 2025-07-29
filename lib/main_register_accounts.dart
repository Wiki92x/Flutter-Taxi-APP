// Direct registration script using Firebase Auth
import 'package:flutter/material.dart';
import 'services/auth_firebase_adapter.dart';
import 'utils/firebase_flavor_initializer.dart';
import 'config/app_config.dart';

void main() async {
  runApp(AccountRegistrationApp());
}

class AccountRegistrationApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Account Registration Helper',
      theme: ThemeData.dark(),
      home: RegistrationScreen(),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  String _status = 'Ready to register accounts';
  List<String> _logs = [];
  bool _isRegistering = false;

  void _addLog(String message) {
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)}: $message');
      if (_logs.length > 20) {
        _logs.removeAt(0);
      }
    });
    print(message);
  }

  Future<void> _registerAccounts() async {
    if (_isRegistering) return;
    
    setState(() {
      _isRegistering = true;
      _status = 'Registering accounts...';
      _logs.clear();
    });

    try {
      _addLog('🔧 Initializing Firebase...');
      
      // Initialize Firebase
      AppConfig.setRiderApp();
      bool firebaseInitialized = await FirebaseFlavorInitializer.initialize();
      
      if (!firebaseInitialized) {
        throw Exception('Firebase initialization failed');
      }
      
      _addLog('✅ Firebase initialized successfully');
      
      final authService = AuthFirebaseAdapter();
      
      // Test accounts to register
      final accounts = [
        {
          'type': 'RIDER',
          'name': 'Ahmed Test Rider',
          'email': 'rider.test@ahmed-taxi.com',
          'phone': '+12345551001',
          'password': 'TestPass123!',
          'role': 'rider',
        },
        {
          'type': 'DRIVER',
          'name': 'Hassan Test Driver',
          'email': 'driver.test@ahmed-taxi.com',
          'phone': '+12345551002',
          'password': 'TestPass123!',
          'role': 'driver',
        }
      ];

      for (final account in accounts) {
        _addLog('\\n📝 Registering ${account['type']} account...');
        _addLog('   Email: ${account['email']}');
        
        try {
          final user = await authService.register(
            email: account['email']!,
            password: account['password']!,
            name: account['name']!,
            phone: account['phone']!,
            role: account['role']!,
          );
          
          if (user != null) {
            _addLog('   ✅ ${account['type']} account created successfully!');
            _addLog('   🆔 User ID: ${user['id']}');
          } else {
            _addLog('   ❌ Failed to create ${account['type']} account');
          }
          
        } catch (e) {
          String error = e.toString();
          if (error.contains('already exists') || error.contains('email-already-in-use')) {
            _addLog('   ✅ ${account['type']} account already exists (ready to use)');
          } else {
            _addLog('   ❌ Error: $error');
          }
        }
        
        // Logout after each registration
        try {
          await authService.logout();
        } catch (e) {
          // Ignore logout errors
        }
        
        await Future.delayed(Duration(milliseconds: 500));
      }
      
      setState(() {
        _status = '🎉 Registration Complete!';
      });
      
      _addLog('\\n🎉 REGISTRATION COMPLETE!');
      _addLog('\\n📋 LOGIN CREDENTIALS:');
      _addLog('\\n🧑‍💼 RIDER:');
      _addLog('   Email: rider.test@ahmed-taxi.com');
      _addLog('   Password: TestPass123!');
      _addLog('\\n🚕 DRIVER:');
      _addLog('   Email: driver.test@ahmed-taxi.com');
      _addLog('   Password: TestPass123!');
      _addLog('\\n✅ You can now login to both apps!');
      
    } catch (e, stackTrace) {
      _addLog('❌ FATAL ERROR: $e');
      setState(() {
        _status = 'Registration failed: $e';
      });
    } finally {
      setState(() {
        _isRegistering = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Ahmed Taxi - Account Registration'),
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status: $_status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isRegistering ? null : _registerAccounts,
                child: _isRegistering 
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Registering...'),
                      ],
                    )
                  : Text('Register Test Accounts'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Registration Logs:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 10),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _logs.map((log) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: SelectableText(
                          log,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _logs.clear();
                          _status = 'Logs cleared';
                        });
                      },
                      child: Text('Clear Logs'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
