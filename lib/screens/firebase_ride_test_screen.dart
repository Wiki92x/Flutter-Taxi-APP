// lib/screens/firebase_ride_test_screen.dart
import 'package:flutter/material.dart';
import '../utils/firebase_ride_test_harness.dart';
import '../utils/app_logger_fixed.dart';
import '../services/auth_firebase_adapter.dart';
import '../config/app_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseRideTestScreen extends StatefulWidget {
  const FirebaseRideTestScreen({super.key});

  @override
  State<FirebaseRideTestScreen> createState() => _FirebaseRideTestScreenState();
}

class _FirebaseRideTestScreenState extends State<FirebaseRideTestScreen> {
  final FirebaseRideTestHarness _testHarness = FirebaseRideTestHarness();
  final AuthFirebaseAdapter _authService = AuthFirebaseAdapter();
  
  bool _isLoading = false;
  String _userId = '';
  String _userRole = '';
  List<Map<String, dynamic>> _activeRides = [];
  String _selectedRideId = '';
  Map<String, dynamic> _firestoreStatus = {};
  
  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _checkFirestoreStatus();
    _loadActiveRides();
  }
  
  Future<void> _loadUserInfo() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final userId = await _authService.getUserId();
      final userRole = await _authService.getUserRole();
      
      setState(() {
        _userId = userId ?? 'Not logged in';
        _userRole = userRole ?? 'Unknown';
      });
      
      AppLogger.info('User info loaded: ID=$_userId, Role=$_userRole', tag: 'RideTest');
    } catch (e) {
      AppLogger.error('Error loading user info', tag: 'RideTest', error: e);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _checkFirestoreStatus() async {
    try {
      final status = await _testHarness.checkFirestoreSetup();
      setState(() {
        _firestoreStatus = status;
      });
    } catch (e) {
      AppLogger.error('Error checking Firestore status', tag: 'RideTest', error: e);
    }
  }
  
  Future<void> _loadActiveRides() async {
    try {
      final rides = await _testHarness.getActiveRideRequests();
      setState(() {
        _activeRides = rides;
        if (rides.isNotEmpty && _selectedRideId.isEmpty) {
          _selectedRideId = rides.first['id'];
        }
      });
    } catch (e) {
      AppLogger.error('Error loading active rides', tag: 'RideTest', error: e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appFlavor = AppConfig.appFlavor;
    final bool isRider = appFlavor == 'rider';
    final bool isDriver = appFlavor == 'driver';
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Firebase Ride Test (${appFlavor.toUpperCase()})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadUserInfo();
              _checkFirestoreStatus();
              _loadActiveRides();
            },
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFirestoreStatusCard(),
                const SizedBox(height: 16),
                _buildUserInfoCard(),
                const SizedBox(height: 16),
                _buildTestActionsCard(isRider: isRider, isDriver: isDriver),
                if (_activeRides.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildActiveRidesCard(isDriver: isDriver),
                ],
              ],
            ),
          ),
    );
  }
  
  Widget _buildFirestoreStatusCard() {
    final bool isConnected = (_firestoreStatus['writeSuccessful'] == true) && 
                            (_firestoreStatus['readSuccessful'] == true);
    
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isConnected ? Icons.cloud_done : Icons.cloud_off,
                  color: isConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Firebase Firestore Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isConnected 
                ? 'Firestore is properly configured and accessible'
                : 'Firestore is not properly configured or accessible',
              style: TextStyle(
                color: isConnected ? Colors.green : Colors.red,
              ),
            ),
            if (_firestoreStatus.isNotEmpty && _firestoreStatus['error'] == null) ...[
              const SizedBox(height: 8),
              Text('✅ Write test: ${_firestoreStatus['writeSuccessful'] == true ? 'Passed' : 'Failed'}'),
              Text('✅ Read test: ${_firestoreStatus['readSuccessful'] == true ? 'Passed' : 'Failed'}'),
              Text('✅ Cleanup test: ${_firestoreStatus['cleanupSuccessful'] == true ? 'Passed' : 'Failed'}'),
            ],
            if (_firestoreStatus.isNotEmpty && _firestoreStatus['error'] != null) ...[
              const SizedBox(height: 8),
              Text('❌ Error: ${_firestoreStatus['error']}', style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildUserInfoCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.person),
                const SizedBox(width: 8),
                Text(
                  'User Information',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('User ID: $_userId'),
            Text('Role: $_userRole'),
            Text('App Flavor: ${AppConfig.appFlavor}'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTestActionsCard({required bool isRider, required bool isDriver}) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.science),
                const SizedBox(width: 8),
                Text(
                  'Test Actions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (isRider) ...[
              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await _testHarness.simulateRiderRequest(context: context);
                    await _loadActiveRides();
                  } catch (e) {
                    AppLogger.error('Error simulating ride request', tag: 'RideTest', error: e);
                  }
                },
                icon: const Icon(Icons.local_taxi),
                label: const Text('Simulate Ride Request'),
              ),
              const SizedBox(height: 8),
            ],
            
            if (isDriver) ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Select Ride',
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedRideId.isNotEmpty && _activeRides.any((r) => r['id'] == _selectedRideId) 
                          ? _selectedRideId : null,
                      hint: const Text('Select a ride'),
                      items: _activeRides.map((ride) {
                        return DropdownMenuItem<String>(
                          value: ride['id'],
                          child: Text('${ride['id'].toString().substring(0, 6)}... - ${ride['pickupAddress']}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedRideId = value ?? '';
                        });
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadActiveRides,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _selectedRideId.isEmpty ? null : () async {
                  try {
                    await _testHarness.simulateDriverAccept(
                      context: context, 
                      rideId: _selectedRideId,
                    );
                    await _loadActiveRides();
                  } catch (e) {
                    AppLogger.error('Error accepting ride', tag: 'RideTest', error: e);
                  }
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Accept Selected Ride'),
              ),
            ],
            
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            Text('Full Ride Flow Test', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await _testHarness.runFullRideFlowTest(context: context);
                  await _loadActiveRides();
                } catch (e) {
                  AppLogger.error('Error running full flow test', tag: 'RideTest', error: e);
                }
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Run Full Test'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActiveRidesCard({required bool isDriver}) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.list_alt),
                    const SizedBox(width: 8),
                    Text(
                      'Active Ride Requests',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: _loadActiveRides,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_activeRides.isEmpty)
              const Text('No active ride requests found'),
            if (_activeRides.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _activeRides.length,
                itemBuilder: (context, index) {
                  final ride = _activeRides[index];
                  final rideId = ride['id'];
                  final pickupAddress = ride['pickupAddress'] ?? 'Unknown location';
                  final destination = ride['destinationAddress'] ?? 'Unknown destination';
                  final Timestamp? createdAt = ride['createdAt'];
                  
                  return ListTile(
                    title: Text(pickupAddress),
                    subtitle: Text(
                      'To: $destination\n'
                      'Created: ${createdAt != null ? createdAt.toDate().toString() : 'Unknown time'}'
                    ),
                    trailing: isDriver ? ElevatedButton(
                      onPressed: () async {
                        try {
                          await _testHarness.simulateDriverAccept(
                            context: context, 
                            rideId: rideId,
                          );
                          await _loadActiveRides();
                        } catch (e) {
                          AppLogger.error('Error accepting ride', tag: 'RideTest', error: e);
                        }
                      },
                      child: const Text('Accept'),
                    ) : null,
                    isThreeLine: true,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
