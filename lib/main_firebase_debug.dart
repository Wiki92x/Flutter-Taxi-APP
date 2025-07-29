// Firebase Debug Test - Comprehensive Firebase Integration Check
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'utils/app_logger_fixed.dart';
import 'config/app_config.dart';
import 'firebase_options.dart';
import 'utils/firebase_flavor_initializer.dart';
import 'services/firebase_service.dart';

void main() async {
  print('🔥 FIREBASE DEBUG TEST STARTING 🔥');
  
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print('✅ Flutter binding initialized');
    
    runApp(FirebaseDebugApp());
    
  } catch (e, stackTrace) {
    print('❌ CRITICAL ERROR in main: $e');
    print('Stack trace: $stackTrace');
    
    runApp(MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.white),
              Text('CRITICAL ERROR: $e', 
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class FirebaseDebugApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Debug Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: FirebaseDebugScreen(),
    );
  }
}

class FirebaseDebugScreen extends StatefulWidget {
  @override
  _FirebaseDebugScreenState createState() => _FirebaseDebugScreenState();
}

class _FirebaseDebugScreenState extends State<FirebaseDebugScreen> {
  List<String> logs = [];
  String currentTest = 'Ready to start';
  bool isRunning = false;
  
  void _addLog(String message, {bool isError = false}) {
    setState(() {
      String timestamp = DateTime.now().toString().substring(11, 19);
      String prefix = isError ? '❌' : '✅';
      logs.add('[$timestamp] $prefix $message');
      if (logs.length > 20) {
        logs.removeAt(0);
      }
    });
    print('FIREBASE_DEBUG: $message');
  }
  
  Future<void> _runFirebaseTests() async {
    if (isRunning) return;
    
    setState(() {
      isRunning = true;
      logs.clear();
      currentTest = 'Starting Firebase tests...';
    });
    
    try {
      // Test 1: App Config
      _addLog('Test 1: Checking App Configuration');
      AppConfig.setRiderApp();
      _addLog('App flavor set to: ${AppConfig.appFlavor}');
      _addLog('Is rider app: ${AppConfig.isRiderApp}');
      
      await Future.delayed(Duration(milliseconds: 500));
      
      // Test 2: Firebase Options Check
      _addLog('Test 2: Checking Firebase Options');
      setState(() { currentTest = 'Checking Firebase Options...'; });
      
      try {
        final options = DefaultFirebaseOptions.currentPlatform;
        _addLog('Project ID: ${options.projectId}');
        _addLog('App ID: ${options.appId}');
        _addLog('API Key: ${options.apiKey.substring(0, 10)}...');
        _addLog('Message Sender ID: ${options.messagingSenderId}');
      } catch (e) {
        _addLog('Firebase options error: $e', isError: true);
      }
      
      await Future.delayed(Duration(milliseconds: 500));
      
      // Test 3: Firebase Core Initialization
      _addLog('Test 3: Firebase Core Initialization');
      setState(() { currentTest = 'Initializing Firebase Core...'; });
      
      bool coreInitialized = false;
      try {
        // Check if already initialized
        try {
          Firebase.app();
          _addLog('Firebase already initialized');
          coreInitialized = true;
        } catch (e) {
          _addLog('Firebase not initialized, initializing now...');
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
          _addLog('Firebase initialized successfully');
          coreInitialized = true;
        }
      } catch (e, stackTrace) {
        _addLog('Firebase initialization failed: $e', isError: true);
        _addLog('Stack trace: ${stackTrace.toString().substring(0, 200)}...', isError: true);
      }
      
      await Future.delayed(Duration(milliseconds: 500));
      
      // Test 4: Firebase Auth Check
      if (coreInitialized) {
        _addLog('Test 4: Firebase Auth Check');
        setState(() { currentTest = 'Testing Firebase Auth...'; });
        
        try {
          final auth = FirebaseAuth.instance;
          _addLog('Firebase Auth instance created');
          _addLog('Current user: ${auth.currentUser?.uid ?? 'Not signed in'}');
          _addLog('Auth state: ${auth.currentUser != null ? 'Signed in' : 'Not signed in'}');
        } catch (e) {
          _addLog('Firebase Auth error: $e', isError: true);
        }
        
        await Future.delayed(Duration(milliseconds: 500));
        
        // Test 5: Firestore Check
        _addLog('Test 5: Firestore Connection Check');
        setState(() { currentTest = 'Testing Firestore...'; });
        
        try {
          final firestore = FirebaseFirestore.instance;
          _addLog('Firestore instance created');
          
          // Try to write and read a test document
          final testCollection = firestore.collection('debug_test');
          final testDoc = await testCollection.add({
            'timestamp': FieldValue.serverTimestamp(),
            'test': 'firebase_debug',
            'flavor': AppConfig.appFlavor,
          });
          _addLog('Test document created: ${testDoc.id}');
          
          // Try to read it back
          final docSnapshot = await testDoc.get();
          if (docSnapshot.exists) {
            _addLog('Test document read successfully');
            final data = docSnapshot.data() as Map<String, dynamic>;
            _addLog('Document data: ${data['test']}');
          }
          
          // Clean up
          await testDoc.delete();
          _addLog('Test document deleted');
          
        } catch (e, stackTrace) {
          _addLog('Firestore error: $e', isError: true);
          _addLog('Firestore stack trace: ${stackTrace.toString().substring(0, 200)}...', isError: true);
        }
        
        await Future.delayed(Duration(milliseconds: 500));
        
        // Test 6: Firebase Service Integration
        _addLog('Test 6: Firebase Service Integration');
        setState(() { currentTest = 'Testing Firebase Service...'; });
        
        try {
          final firebaseService = FirebaseService();
          await firebaseService.initialize();
          _addLog('Firebase Service initialized');
          
          // Test user sign-in status
          final isSignedIn = firebaseService.isUserSignedIn();
          _addLog('User signed in: $isSignedIn');
          
        } catch (e) {
          _addLog('Firebase Service error: $e', isError: true);
        }
        
        await Future.delayed(Duration(milliseconds: 500));
        
        // Test 7: Flavor Initializer
        _addLog('Test 7: Flavor Initializer');
        setState(() { currentTest = 'Testing Flavor Initializer...'; });
        
        try {
          final flavorResult = await FirebaseFlavorInitializer.initialize();
          _addLog('Flavor initializer result: $flavorResult');
          
          final projectId = FirebaseFlavorInitializer.getProjectId();
          _addLog('Project ID from flavor initializer: $projectId');
          
          final packageName = FirebaseFlavorInitializer.getPackageName();
          _addLog('Package name: $packageName');
          
        } catch (e) {
          _addLog('Flavor initializer error: $e', isError: true);
        }
      }
      
      setState(() { currentTest = 'All tests completed!'; });
      _addLog('🎉 Firebase debugging completed!');
      
    } catch (e, stackTrace) {
      _addLog('Test suite error: $e', isError: true);
      setState(() { currentTest = 'Tests failed with error'; });
    } finally {
      setState(() { isRunning = false; });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('🔥 Firebase Debug Test'),
        backgroundColor: Colors.red[800],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[900],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Test:',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      currentTest,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              
              // Controls
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isRunning ? null : _runFirebaseTests,
                      child: Text(isRunning ? 'Running Tests...' : 'Run Firebase Tests'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        logs.clear();
                        currentTest = 'Logs cleared';
                      });
                    },
                    child: Text('Clear'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              // Logs
              Text(
                'Debug Logs:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              
              SizedBox(height: 8),
              
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: logs.map((log) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
                          log,
                          style: TextStyle(
                            color: log.contains('❌') ? Colors.red[300] : Colors.green[300],
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
