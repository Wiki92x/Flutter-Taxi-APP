// Simple test main file to debug Android APK issues
import 'package:flutter/material.dart';
import 'utils/app_logger_fixed.dart';
import 'config/app_config.dart';

void main() async {
  print('=== SIMPLE TEST APP STARTING ===');
  
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print('✅ Flutter binding initialized');
    
    // Test app config
    AppConfig.setRiderApp();
    print('✅ App config set to rider: ${AppConfig.appFlavor}');
    
    // Test logger
    AppLogger.info('Simple test app starting', tag: 'SimpleTest');
    print('✅ Logger working');
    
    runApp(SimpleTestApp());
    print('✅ App launched');
    
  } catch (e, stackTrace) {
    print('❌ ERROR in main: $e');
    print('Stack trace: $stackTrace');
    
    // Try to show error screen anyway
    runApp(MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.white),
              Text('ERROR: $e', 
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

class SimpleTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    print('✅ Building SimpleTestApp widget');
    
    return MaterialApp(
      title: 'Ahmed Taxi - Simple Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: SimpleTestHome(),
    );
  }
}

class SimpleTestHome extends StatefulWidget {
  @override
  _SimpleTestHomeState createState() => _SimpleTestHomeState();
}

class _SimpleTestHomeState extends State<SimpleTestHome> {
  String status = 'Initializing...';
  List<String> logs = [];
  
  @override
  void initState() {
    super.initState();
    print('✅ SimpleTestHome initialized');
    _runTests();
  }
  
  void _addLog(String message) {
    setState(() {
      logs.add(message);
      if (logs.length > 10) {
        logs.removeAt(0);
      }
    });
    print('LOG: $message');
  }
  
  Future<void> _runTests() async {
    _addLog('Starting diagnostic tests...');
    
    try {
      // Test 1: Basic Flutter functionality
      await Future.delayed(Duration(milliseconds: 500));
      _addLog('✅ Test 1: Flutter delays working');
      
      // Test 2: State management
      setState(() {
        status = 'Running tests...';
      });
      _addLog('✅ Test 2: State management working');
      
      // Test 3: App config
      _addLog('App flavor: ${AppConfig.appFlavor}');
      _addLog('Is rider app: ${AppConfig.isRiderApp}');
      _addLog('✅ Test 3: App config working');
      
      // Test 4: Logger
      AppLogger.info('Test log message', tag: 'SimpleTest');
      _addLog('✅ Test 4: Logger working');
      
      await Future.delayed(Duration(milliseconds: 500));
      setState(() {
        status = 'All tests passed! ✅';
      });
      _addLog('🎉 All basic tests completed successfully');
      
    } catch (e, stackTrace) {
      _addLog('❌ Test failed: $e');
      setState(() {
        status = 'Tests failed: $e';
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Ahmed Taxi - Debug Test'),
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Status: $status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Debug Logs:',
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
                      children: logs.map((log) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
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
              SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _runTests,
                      child: Text('Run Tests Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          logs.clear();
                          status = 'Logs cleared';
                        });
                      },
                      child: Text('Clear Logs'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: EdgeInsets.symmetric(vertical: 12),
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
