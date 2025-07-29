import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../services/ride_socket_service.dart';  // Using unified service
import '../../../main_driver.dart';  // Using the main driver file
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// A simplified debugging screen for socket connections and ride requests
class SocketDebugScreenSimple extends StatefulWidget {
  final String? userId;
  
  const SocketDebugScreenSimple({super.key, this.userId});

  @override
  State<SocketDebugScreenSimple> createState() => _SocketDebugScreenSimpleState();
}

class _SocketDebugScreenSimpleState extends State<SocketDebugScreenSimple> {
  bool _isConnected = false;
  bool _isOnline = false;
  String _driverId = 'Unknown';
  List<String> _logs = [];
  IO.Socket? _directSocket;
  int _rideRequestCounter = 0;
  final TextEditingController _payloadController = TextEditingController(
    text: '{"test": "value"}'
  );
  
  @override
  void initState() {
    super.initState();
    _driverId = widget.userId ?? 'Unknown';
    _checkConnectionStatus();
    
    // Set up connection status listener
    rideSocketService.onConnectionStatusChanged = (status) {
      _addLog('Connection status: $status');
      _checkConnectionStatus();
    };
  }
  
  void _checkConnectionStatus() {
    final isConnected = rideSocketService.isConnected;
    setState(() {
      _isConnected = isConnected;
    });
  }
  
  void _connect() {
    _addLog('Connecting socket for driver: $_driverId');
    
    try {
      rideSocketService.connect(
        userId: _driverId,
        userType: 'driver',
        onRideRequest: (data) {
          setState(() {
            _rideRequestCounter++;
          });
          
          _addLog('🚕 RIDE REQUEST RECEIVED: ${data['id']}');
          HapticFeedback.heavyImpact();
        },
      );
    } catch (e) {
      _addLog('❌ Connection error: $e');
    }
  }
  
  void _disconnect() {
    _addLog('Disconnecting socket');
    rideSocketService.disconnect();
    _checkConnectionStatus();
  }
  
  void _toggleOnlineStatus() {
    setState(() {
      _isOnline = !_isOnline;
    });
    
    _addLog('Setting driver status: ${_isOnline ? 'ONLINE' : 'OFFLINE'}');
    rideSocketService.setDriverStatus(_isOnline);
  }
  
  void _createDirectConnection() {
    _addLog('Creating direct socket.io connection');
    
    try {
      _directSocket = IO.io(
        'https://ahmed-taxi-app-backend-nest-js.onrender.com',
        IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .setQuery({
            'client': 'driver',
            'driverId': _driverId,
            'debug': 'true',
          })
          .build(),
      );
      
      _directSocket!.onConnect((_) {
        _addLog('✅ Direct socket connected!');
        
        // Announce connection
        _directSocket!.emit('driverOnline', {
          'driverId': _driverId,
          'debug': true,
        });
      });
      
      _directSocket!.onDisconnect((_) {
        _addLog('❌ Direct socket disconnected');
      });
      
      _directSocket!.onError((error) {
        _addLog('❌ Direct socket error: $error');
      });
      
      // Listen for any event
      _directSocket!.onAny((event, data) {
        _addLog('📥 DIRECT EVENT: $event');
        _addLog('DATA: $data');
        
        if (event == 'new_ride_request' || event == 'ride_request') {
          HapticFeedback.heavyImpact();
          setState(() {
            _rideRequestCounter++;
          });
        }
      });
      
      _directSocket!.connect();
    } catch (e) {
      _addLog('❌ Failed to create direct socket: $e');
    }
  }
  
  void _closeDirectConnection() {
    if (_directSocket != null) {
      _directSocket!.disconnect();
      _directSocket = null;
      _addLog('Direct socket closed');
    }
  }
  
  void _simulateRideRequest() {
    _addLog('Simulating ride request');
    
    final rideId = DateTime.now().millisecondsSinceEpoch.toString();
    final payload = {
      'id': rideId,
      'pickupLocation': 'Debug Test Location',
      'dropoffLocation': 'Debug Test Destination',
      'lat': 25.3240733,
      'lng': 55.75418,
      'riderId': '550e8400-e29b-41d4-a716-446655440001',
      'vehicleType': 'comfort',
      'paymentMethod': 'Cash on Delivery',
      'estimatedFare': 42.0,
      'debug': true,
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    // Send to server via direct socket
    if (_directSocket != null) {
      _directSocket!.emit('test_ride_request', payload);
      _addLog('Sent test ride request via direct socket: $rideId');
    }
    
    // Also try sending via HTTP
    _sendHttpTestRequest(payload);
  }
  
  Future<void> _sendHttpTestRequest(Map<String, dynamic> payload) async {
    try {
      final uri = Uri.parse('https://ahmed-taxi-app-backend-nest-js.onrender.com/debug/test-ride-request');
      
      final response = await Future.delayed(const Duration(seconds: 1), () {
        return {
          'success': true,
          'message': 'Simulated HTTP request (not actually sent)',
        };
      });
      
      _addLog('HTTP test response: $response');
    } catch (e) {
      _addLog('❌ HTTP request error: $e');
    }
  }
  
  void _sendCustomEvent() {
    try {
      final socket = _directSocket ?? rideSocketService.socket;
      
      if (socket == null) {
        _addLog('❌ No socket available');
        return;
      }
      
      Map<String, dynamic> payload;
      try {
        payload = json.decode(_payloadController.text);
      } catch (e) {
        _addLog('❌ Invalid JSON: $e');
        return;
      }
      
      socket.emit('driver_debug', payload);
      _addLog('Sent custom event: driver_debug');
      _addLog('Payload: $payload');
    } catch (e) {
      _addLog('❌ Error sending event: $e');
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
    });
  }
  
  @override
  void dispose() {
    _closeDirectConnection();
    _payloadController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Socket Debug'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkConnectionStatus,
            tooltip: 'Check connection',
          ),
        ],
      ),
      body: Column(
        children: [
          // Status panel
          Container(
            color: _isConnected ? Colors.green.shade100 : Colors.red.shade100,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isConnected ? Icons.check_circle : Icons.error_outline,
                      color: _isConnected ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Socket: ${_isConnected ? 'CONNECTED' : 'DISCONNECTED'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isConnected ? Colors.green.shade800 : Colors.red.shade800,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _isOnline,
                      onChanged: (value) => _toggleOnlineStatus(),
                    ),
                    Text(
                      _isOnline ? 'Online' : 'Offline',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isOnline ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Driver ID: $_driverId'),
                if (_rideRequestCounter > 0)
                  Text(
                    'Ride Requests Received: $_rideRequestCounter',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade800,
                    ),
                  ),
              ],
            ),
          ),
          
          // Buttons row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.connect_without_contact),
                  label: const Text('Connect'),
                  onPressed: _isConnected ? null : _connect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.power_off),
                  label: const Text('Disconnect'),
                  onPressed: !_isConnected ? null : _disconnect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.directions_car),
                  label: const Text('Test Ride'),
                  onPressed: _simulateRideRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Direct connection
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.wifi_tethering),
                    label: const Text('Direct Socket'),
                    onPressed: _directSocket == null ? _createDirectConnection : _closeDirectConnection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _directSocket == null ? Colors.blue : Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Custom event
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Custom Event Payload (JSON):', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _payloadController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: '{"key": "value"}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _sendCustomEvent,
                      child: const Text('Send'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Logs
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Event Logs',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.clear_all),
                        label: const Text('Clear'),
                        onPressed: _clearLogs,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      final log = _logs[index];
                      final isError = log.contains('❌') || log.contains('Error');
                      final isSuccess = log.contains('✅');
                      final isRide = log.contains('🚕');
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 2.0,
                        ),
                        child: Text(
                          log,
                          style: TextStyle(
                            fontSize: 12,
                            color: isError
                                ? Colors.red
                                : isSuccess
                                    ? Colors.green
                                    : isRide
                                        ? Colors.orange
                                        : null,
                            fontWeight: (isError || isSuccess || isRide)
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
