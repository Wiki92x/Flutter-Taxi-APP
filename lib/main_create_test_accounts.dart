// Registration helper to create test accounts for both rider and driver
import 'package:flutter/material.dart';
import 'services/auth_firebase_adapter.dart';
import 'utils/app_logger_fixed.dart';
import 'utils/firebase_flavor_initializer.dart';
import 'config/app_config.dart';

void main() async {
  print('🚀 AHMED TAXI - TEST ACCOUNT CREATOR');
  print('=====================================');
  
  try {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Initialize Firebase
    print('🔧 Initializing Firebase...');
    AppConfig.setRiderApp(); // Set default config
    bool firebaseInitialized = await FirebaseFlavorInitializer.initialize();
    
    if (!firebaseInitialized) {
      print('❌ Firebase initialization failed');
      return;
    }
    
    print('✅ Firebase initialized successfully');
    
    // Create AuthFirebaseAdapter instance
    final authService = AuthFirebaseAdapter();
    
    // Test account credentials
    final testAccounts = [
      {
        'type': 'rider',
        'name': 'Ahmed Test Rider',
        'email': 'rider.test@ahmed-taxi.com',
        'phone': '+12345551001',
        'password': 'TestPass123!',
        'role': 'rider',
      },
      {
        'type': 'driver',
        'name': 'Hassan Test Driver',
        'email': 'driver.test@ahmed-taxi.com',
        'phone': '+12345551002',
        'password': 'TestPass123!',
        'role': 'driver',
      }
    ];
    
    print('\\n🎯 Creating test accounts...');
    print('-----------------------------');
    
    for (final account in testAccounts) {
      print('\\n📝 Creating ${account['type']?.toUpperCase()} account...');
      print('   Name: ${account['name']}');
      print('   Email: ${account['email']}');
      print('   Phone: ${account['phone']}');
      
      try {
        final user = await authService.register(
          email: account['email']!,
          password: account['password']!,
          name: account['name']!,
          phone: account['phone']!,
          role: account['role']!,
        );
        
        if (user != null) {
          print('   ✅ ${account['type']?.toUpperCase()} account created successfully!');
          print('   🆔 User ID: ${user['id']}');
          print('   👤 Role: ${user['role']}');
        } else {
          print('   ❌ Failed to create ${account['type']} account (null response)');
        }
        
        // Log out after each registration to avoid conflicts
        await authService.logout();
        
      } catch (e) {
        String errorMessage = e.toString();
        if (errorMessage.contains('already exists') || errorMessage.contains('already registered')) {
          print('   ⚠️  ${account['type']?.toUpperCase()} account already exists (this is okay for testing)');
        } else {
          print('   ❌ Error creating ${account['type']} account: $errorMessage');
        }
      }
      
      // Small delay between registrations
      await Future.delayed(Duration(milliseconds: 500));
    }
    
    print('\\n🎉 TEST ACCOUNT CREATION COMPLETE!');
    print('===================================');
    print('\\n📋 LOGIN CREDENTIALS:');
    print('\\n🧑‍💼 RIDER ACCOUNT:');
    print('   Email: rider.test@ahmed-taxi.com');
    print('   Password: TestPass123!');
    print('\\n🚕 DRIVER ACCOUNT:');
    print('   Email: driver.test@ahmed-taxi.com');
    print('   Password: TestPass123!');
    print('\\n💡 HOW TO TEST:');
    print('   1. Open the RIDER app → Login with rider credentials');
    print('   2. Open the DRIVER app → Login with driver credentials');
    print('   3. Book a ride from rider app');
    print('   4. Accept the ride from driver app');
    print('   5. Test the full ride flow!');
    print('\\n🔧 Note: If accounts already exist, you can use the credentials above to login directly.');
    
  } catch (e, stackTrace) {
    print('❌ FATAL ERROR: $e');
    print('Stack trace: $stackTrace');
  }
}

// Simple app wrapper for the registration helper
class TestAccountCreatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ahmed Taxi - Account Creator',
      home: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text('Test Account Creator'),
          backgroundColor: Colors.blue,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_circle, size: 64, color: Colors.white),
              SizedBox(height: 20),
              Text(
                'Check console output for account creation results',
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Text(
                'Accounts created:\\n\\nRIDER: rider.test@ahmed-taxi.com\\nDRIVER: driver.test@ahmed-taxi.com\\n\\nPassword: TestPass123!',
                style: TextStyle(color: Colors.green, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
