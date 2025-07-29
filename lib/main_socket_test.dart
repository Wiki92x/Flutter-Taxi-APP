import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';

void main() {
  runApp(SocketTestApp());
}

class SocketTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Socket Connection Test',
      theme: ThemeData(primarySwatch: Colors.green),
      home: SocketTestScreen(),
    );
  }
}

class SocketTestScreen extends StatefulWidget {
  @override
  _SocketTestScreenState createState() => _SocketTestScreenState();
}

class _SocketTestScreenState extends State<SocketTestScreen> {
  IO.Socket? driverSocket;
  IO.Socket? riderSocket;
  String driverStatus = 'Disconnected';
  String riderStatus = 'Disconnected';
  String messages = '';
  bool isDriverOnline = false;
  bool isRiderOnline = false;

  // Use a simple web-safe URL for testing
  String get socketUrl => 'http://localhost:3000';

  void addMessage(String message) {
    setState(() {
      messages += '[${DateTime.now().toLocal().toString().substring(11, 19)}] $message\n';
    });
  }

  void connectDriver() {
    driverSocket = IO.io(
      socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setQuery({'client': 'driver', 'driverId': 'f55634bb-e622-49d3-8d73-519b7adc87ef'})
          .build(),
    );

    driverSocket!.onConnect((_) {
      setState(() {
        driverStatus = 'Connected';
        isDriverOnline = true;
      });
      addMessage('🚗 DRIVER: Connected to server');
      
      // Register driver as online with a test location
      driverSocket!.emit('driverOnline', {
        'driverId': 'f55634bb-e622-49d3-8d73-519b7adc87ef',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'isAvailable': true
      });
      addMessage('🚗 DRIVER: Registered as online with location');
    });

    driverSocket!.onDisconnect((_) {
      setState(() {
        driverStatus = 'Disconnected';
        isDriverOnline = false;
      });
      addMessage('🚗 DRIVER: Disconnected from server');
    });

    driverSocket!.on('ride_request', (data) {
      addMessage('🚗 DRIVER: Received ride request: ${data.toString()}');
    });

    driverSocket!.connect();
  }

  void connectRider() {
    riderSocket = IO.io(
      socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setQuery({'client': 'rider', 'riderId': '09305258-77ec-449a-a037-cb93016fd90a'})
          .build(),
    );

    riderSocket!.onConnect((_) {
      setState(() {
        riderStatus = 'Connected';
        isRiderOnline = true;
      });
      addMessage('🚕 RIDER: Connected to server');
      
      // Register rider as online
      riderSocket!.emit('riderOnline', {
        'riderId': '09305258-77ec-449a-a037-cb93016fd90a',
        'latitude': 37.7849,
        'longitude': -122.4094
      });
      addMessage('🚕 RIDER: Registered as online');
    });

    riderSocket!.onDisconnect((_) {
      setState(() {
        riderStatus = 'Disconnected';
        isRiderOnline = false;
      });
      addMessage('🚕 RIDER: Disconnected from server');
    });

    riderSocket!.on('ride_accepted', (data) {
      addMessage('🚕 RIDER: Received ride accepted: ${data.toString()}');
    });

    riderSocket!.connect();
  }

  void requestRide() {
    if (riderSocket != null && isRiderOnline) {
      final rideData = {
        'id': 'test_ride_${DateTime.now().millisecondsSinceEpoch}',
        'pickupLocation': 'Test Pickup Location',
        'dropoffLocation': 'Test Dropoff Location',
        'lat': 37.7849,
        'lng': -122.4094,
        'riderId': '09305258-77ec-449a-a037-cb93016fd90a'
      };
      
      riderSocket!.emit('request_ride', rideData);
      addMessage('🚕 RIDER: Sent ride request: ${rideData.toString()}');
    } else {
      addMessage('❌ RIDER: Not connected or not online');
    }
  }

  void disconnect() {
    driverSocket?.disconnect();
    riderSocket?.disconnect();
    setState(() {
      driverStatus = 'Disconnected';
      riderStatus = 'Disconnected';
      isDriverOnline = false;
      isRiderOnline = false;
    });
    addMessage('🔌 All connections closed');
  }

  @override
  void dispose() {
    driverSocket?.disconnect();
    riderSocket?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Socket Test - Driver & Rider'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('Driver Status: $driverStatus',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: !isDriverOnline ? connectDriver : null,
                        child: Text('Connect Driver'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      Text('Rider Status: $riderStatus',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: !isRiderOnline ? connectRider : null,
                        child: Text('Connect Rider'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(
                  onPressed: isRiderOnline ? requestRide : null,
                  child: Text('Send Ride Request'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                SizedBox(width: 16),
                ElevatedButton(
                  onPressed: disconnect,
                  child: Text('Disconnect All'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Messages:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    messages.isEmpty ? 'No messages yet...' : messages,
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
