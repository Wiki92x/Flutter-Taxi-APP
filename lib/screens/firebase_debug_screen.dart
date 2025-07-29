// lib/screens/firebase_debug_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import '../utils/app_logger_fixed.dart';
import '../utils/firebase_debugger.dart'; // Import our new debugger
import '../utils/firebase_initializer.dart'; // Import our new initializer
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import 'package:flutter/foundation.dart';

class FirebaseDebugScreen extends StatefulWidget {
  const FirebaseDebugScreen({super.key});

  @override
  State<FirebaseDebugScreen> createState() => _FirebaseDebugScreenState();
}

class _FirebaseDebugScreenState extends State<FirebaseDebugScreen> {
  bool _isFirebaseInitialized = false;
  bool _isAuthAvailable = false;
  bool _isFirestoreAvailable = false;
  bool _isRealtimeDbAvailable = false;
  String _errorMessage = '';
  List<String> _logMessages = [];
  Map<String, dynamic> _diagnosticResults = {};

  @override
  void initState() {
    super.initState();
    _checkFirebaseStatus();
    _runDiagnostics();
  }
  
  // Run our new comprehensive diagnostics
  Future<void> _runDiagnostics() async {
    try {
      final debugResult = await FirebaseDebugger.runDiagnostics();
      setState(() {
        _diagnosticResults = debugResult.diagnosticData;
        _logMessages.add('Diagnostics completed: ${debugResult.diagnosticMessages.length} items checked');
      });
    } catch (e) {
      setState(() {
        _logMessages.add('Diagnostics error: $e');
      });
    }
  }

  void _addLog(String message) {
    setState(() {
      _logMessages.add(message);
      AppLogger.info(message, tag: 'FirebaseDebug');
    });
  }

  Future<void> _checkFirebaseStatus() async {
    try {
      _addLog('Checking Firebase initialization status...');
      _addLog('Platform: ${defaultTargetPlatform.toString()}');
      
      // Check if Firebase is already initialized
      try {
        Firebase.app();
        setState(() {
          _isFirebaseInitialized = true;
        });
        _addLog('✅ Firebase is already initialized');
      } catch (e) {
        _addLog('Firebase is not initialized yet: ${e.toString()}');
      }

      // Try to initialize Firebase if not already initialized
      if (!_isFirebaseInitialized) {
        _addLog('Attempting to initialize Firebase...');
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
          setState(() {
            _isFirebaseInitialized = true;
          });
          _addLog('✅ Firebase initialized successfully');
        } catch (e) {
          _addLog('❌ Failed to initialize Firebase: ${e.toString()}');
          setState(() {
            _errorMessage = e.toString();
          });
        }
      }

      // Check Firebase Auth
      if (_isFirebaseInitialized) {
        try {
          FirebaseAuth.instance;
          setState(() {
            _isAuthAvailable = true;
          });
          _addLog('✅ Firebase Auth is available');
        } catch (e) {
          _addLog('❌ Firebase Auth is not available: ${e.toString()}');
        }

        // Check Firestore
        try {
          FirebaseFirestore.instance;
          setState(() {
            _isFirestoreAvailable = true;
          });
          _addLog('✅ Firestore is available');
        } catch (e) {
          _addLog('❌ Firestore is not available: ${e.toString()}');
        }

        // Check Realtime Database
        try {
          FirebaseDatabase.instance;
          setState(() {
            _isRealtimeDbAvailable = true;
          });
          _addLog('✅ Realtime Database is available');
        } catch (e) {
          _addLog('❌ Realtime Database is not available: ${e.toString()}');
        }
      }
    } catch (e) {
      _addLog('❌ Unexpected error checking Firebase status: ${e.toString()}');
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _testFirebaseAuth() async {
    try {
      _addLog('Testing Firebase Auth anonymous sign in...');
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      _addLog('✅ Anonymous auth successful: ${userCredential.user?.uid}');
    } catch (e) {
      _addLog('❌ Anonymous auth failed: ${e.toString()}');
    }
  }

  Future<void> _testFirestore() async {
    try {
      _addLog('Testing Firestore connection...');
      final testDoc = await FirebaseFirestore.instance
          .collection('test')
          .doc('connectivity')
          .get();
      _addLog('✅ Firestore connection successful: ${testDoc.exists ? 'Document exists' : 'Document does not exist'}');
    } catch (e) {
      _addLog('❌ Firestore test failed: ${e.toString()}');
    }
  }

  Future<void> _testRealtimeDb() async {
    try {
      _addLog('Testing Realtime Database connection...');
      final ref = FirebaseDatabase.instance.ref('test/connectivity');
      await ref.set({
        'timestamp': ServerValue.timestamp,
        'platform': defaultTargetPlatform.toString()
      });
      _addLog('✅ Realtime Database connection successful');
    } catch (e) {
      _addLog('❌ Realtime Database test failed: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Debug'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Firebase Status',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatusCard('Firebase Initialized', _isFirebaseInitialized),
            _buildStatusCard('Firebase Auth', _isAuthAvailable),
            _buildStatusCard('Firestore', _isFirestoreAvailable),
            _buildStatusCard('Realtime Database', _isRealtimeDbAvailable),
            if (_errorMessage.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Error:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(_errorMessage),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Test Firebase Services',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _isFirebaseInitialized && _isAuthAvailable
                      ? _testFirebaseAuth
                      : null,
                  child: const Text('Test Auth'),
                ),
                ElevatedButton(
                  onPressed: _isFirebaseInitialized && _isFirestoreAvailable
                      ? _testFirestore
                      : null,
                  child: const Text('Test Firestore'),
                ),
                ElevatedButton(
                  onPressed: _isFirebaseInitialized && _isRealtimeDbAvailable
                      ? _testRealtimeDb
                      : null,
                  child: const Text('Test Realtime DB'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Debug Log',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey),
              ),
              height: 300,
              child: ListView.builder(
                itemCount: _logMessages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(_logMessages[index]),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: _checkFirebaseStatus,
                child: const Text('Refresh Status'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, bool isAvailable) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: ListTile(
        title: Text(title),
        trailing: Icon(
          isAvailable ? Icons.check_circle : Icons.error,
          color: isAvailable ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
