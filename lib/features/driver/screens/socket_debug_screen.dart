import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../theme/app_theme_fixed.dart';
import '../../../services/ride_socket_service.dart';  // Updated to use unified service
import '../../../features/auth/services/auth_service.dart';
import '../utils/ride_request_debugger.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// A specialized debugging tool to verify socket connections and event handling
class SocketDebugScreen extends StatefulWidget {
  const SocketDebugScreen({super.key});

  @override
  State<SocketDebugScreen> createState() => _SocketDebugScreenState();
}

class _SocketDebugScreenState extends State<SocketDebugScreen> {
  String _driverId = '';
  List<String> _logs = [];
  bool _isConnected = false;
  bool _isManualSocketActive = false;
  IO.Socket? _manualSocket;
  final TextEditingController _eventController = TextEditingController(text: 'ping');
  final TextEditingController _payloadController = TextEditingController(text: '{"message": "ping from driver"}');
  final TextEditingController _rideIdController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    _initialize();
  }
  
  Future<void> _initialize() async {
    try {
      final authService = AuthService();
      final userId = await authService.getUserId();
      if (userId != null) {
        setState(() {
          _driverId = userId;
        });
        _addLog('Driver ID: $userId');
      } else {
        _addLog('ERROR: No driver ID found');
      }
    } catch (e) {
      _addLog('ERROR: Failed to get driver ID: $e');
    }
  }
  
  void _connectManualSocket() {
    try {
      _addLog('Creating direct socket connection...');
      
      // Create new socket connection
      _manualSocket = IO.io(
        'https://ahmed-taxi-app-backend-nest-js.onrender.com',
        IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setQuery({
            'client': 'driver',
            'driverId': _driverId,
            'debug': 'true',
            'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
          })
          .build(),
      );
      
      // Setup listeners
      _manualSocket!.onConnect((_) {
        _addLog('✅ Manual socket connected!');
        setState(() {
          _isManualSocketActive = true;
        });
        
        // Announce connection
        _manualSocket!.emit('driverOnline', {
          'driverId': _driverId,
          'debug': true,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
      
      _manualSocket!.onDisconnect((_) {
        _addLog('❌ Manual socket disconnected');
        setState(() {
          _isManualSocketActive = false;
        });
      });
      
      _manualSocket!.onError((error) {
        _addLog('❌ Socket error: $error');
      });
      
      // Listen for any event
      _manualSocket!.onAny((event, data) {
        _addLog('📥 EVENT RECEIVED: $event');
        _addLog('DATA: $data');
      });
      
      // Specific listeners for ride request events
      _manualSocket!.on('new_ride_request', (data) {
        _addLog('🚕 RIDE REQUEST: $data');
        HapticFeedback.heavyImpact();
      });
      
      _manualSocket!.on('ride_request', (data) {
        _addLog('🚕 RIDE REQUEST (alt): $data');
        HapticFeedback.heavyImpact();
      });
      
      // Connect
      _manualSocket!.connect();
      _addLog('Manual socket connecting...');
      
    } catch (e) {
      _addLog('❌ Failed to create socket: $e');
    }
  }
  
  void _disconnectManualSocket() {
    if (_manualSocket != null) {
      _manualSocket!.disconnect();
      _manualSocket!.dispose();
      _manualSocket = null;
      setState(() {
        _isManualSocketActive = false;
      });
      _addLog('Manual socket disconnected');
    }
  }
  
  void _sendCustomEvent() {
    if (_manualSocket == null || !_isManualSocketActive) {
      _addLog('❌ Socket not connected');
      return;
    }
    
    try {
      final event = _eventController.text.trim();
      
      if (event.isEmpty) {
        _addLog('❌ Event name cannot be empty');
        return;
      }
      
      Map<String, dynamic> payload;
      try {
        payload = json.decode(_payloadController.text);
      } catch (e) {
        _addLog('❌ Invalid JSON payload: $e');
        return;
      }
      
      _manualSocket!.emit(event, payload);
      _addLog('📤 Sent event: $event');
      _addLog('📤 Payload: $payload');
    } catch (e) {
      _addLog('❌ Failed to send event: $e');
    }
  }
  
  void _simulateRideRequest() async {
    // Don't require socket connection, we'll use the debugger utility
    _addLog('🚀 Simulating ride request via backend...');
    
    try {
      final rideId = _rideIdController.text.isEmpty 
          ? DateTime.now().millisecondsSinceEpoch.toString()
          : _rideIdController.text;
      
      _addLog('📤 Sending test ride request with ID: $rideId');
      
      // Use our debugger utility to send the request through multiple channels
      final result = await RideRequestDebugger.sendTestRideRequest(
        driverId: _driverId,
        context: context,
      );
      
      _addLog('📤 Test ride request result: $result');
      
      // If we have an active socket, also listen for the response
      if (_manualSocket != null && _isManualSocketActive) {
        _addLog('� Listening for ride request events...');
        
        // Emit to request ride events specifically for this driver
        _manualSocket!.emit('request_test_ride', {
          'driverId': _driverId,
          'rideId': rideId,
        });
      }
      
      HapticFeedback.heavyImpact(); // Vibrate to indicate sent
    } catch (e) {
      _addLog('❌ Failed to simulate ride request: $e');
    }
  }
  
  void _requestActiveDrivers() async {
    _addLog('🔍 Checking active drivers...');
    
    // Use our socket if available
    if (_manualSocket != null && _isManualSocketActive) {
      _manualSocket!.emit('get_active_drivers', {});
      _addLog('📤 Requested active drivers via socket');
    }
    
    // Also use the HTTP endpoint
    try {
      final result = await RideRequestDebugger.checkActiveDrivers(context: context);
      _addLog('� Active drivers result: $result');
    } catch (e) {
      _addLog('❌ Error checking active drivers: $e');
    }
  }
  
  void _addLog(String message) {
    setState(() {
      final timestamp = DateTime.now().toString().substring(11, 19);
      _logs.insert(0, '[$timestamp] $message');
      
      // Limit log size
      if (_logs.length > 100) {
        _logs = _logs.sublist(0, 100);
      }
    });
  }
  
  void _clearLogs() {
    setState(() {
      _logs.clear();
      _addLog('Logs cleared');
    });
  }
  
  @override
  void dispose() {
    _disconnectManualSocket();
    _eventController.dispose();
    _payloadController.dispose();
    _rideIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Socket Debug Tool'),
        backgroundColor: AppThemeFixed.colors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Connection panel
          Container(
            padding: const EdgeInsets.all(16),
            color: _isManualSocketActive ? Colors.green.shade100 : Colors.red.shade100,
            child: Row(
              children: [
                Icon(
                  _isManualSocketActive ? Icons.check_circle : Icons.error_outline,
                  color: _isManualSocketActive ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 10),
                Text(
                  _isManualSocketActive 
                      ? 'Manual Socket Connected' 
                      : 'Manual Socket Disconnected',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isManualSocketActive ? Colors.green.shade800 : Colors.red.shade800,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _isManualSocketActive 
                      ? _disconnectManualSocket 
                      : _connectManualSocket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isManualSocketActive ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(_isManualSocketActive ? 'Disconnect' : 'Connect'),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Custom event section
                  const Text(
                    'Send Custom Event',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _eventController,
                          decoration: const InputDecoration(
                            labelText: 'Event Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _sendCustomEvent,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppThemeFixed.colors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Send'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _payloadController,
                    decoration: const InputDecoration(
                      labelText: 'JSON Payload',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Test actions
                  const Text(
                    'Debug Actions',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _rideIdController,
                          decoration: const InputDecoration(
                            labelText: 'Ride ID (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _simulateRideRequest,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Test Ride Request'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _requestActiveDrivers,
                    child: const Text('Get Active Drivers'),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Logs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Event Logs',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.delete),
                        label: const Text('Clear'),
                        onPressed: _clearLogs,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          final log = _logs[index];
                          final isError = log.contains('ERROR') || log.contains('❌');
                          final isReceived = log.contains('RECEIVED') || log.contains('📥');
                          final isSent = log.contains('Sent') || log.contains('📤');
                          
                          Color? textColor;
                          if (isError) {
                            textColor = Colors.red;
                          } else if (isReceived) {
                            textColor = Colors.green;
                          } else if (isSent) {
                            textColor = Colors.blue;
                          }
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              log,
                              style: TextStyle(
                                fontSize: 12,
                                color: textColor,
                                fontWeight: isError || isReceived ? FontWeight.bold : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
