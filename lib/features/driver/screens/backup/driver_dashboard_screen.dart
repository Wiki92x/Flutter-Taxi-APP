import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../services/ride_socket_service.dart';
import '../services/ride_state_service.dart';
import '../widgets/ride_request_dialog_fixed.dart';
import '../screens/enhanced_ride_tracking_screen.dart';
import '../widgets/driver_drawer.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../main_driver.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  // Use global services from main_driver.dart
  RideStateService get _rideState => rideStateService;
  String _driverId = '';
  bool _isOnline = false;

  // Helper methods for showing snackbars
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
  
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    AppLogger.enter('DriverDashboardScreen.initState', tag: 'Driver');
    
    // Listen to ride state changes
    _rideState.addListener(_onRideStateChanged);
    AppLogger.debug('Driver current online status: ${_rideState.isOnline}', tag: 'Driver');
    
    // Initialize socket connection
    _initializeSocket();
    
    // Initialize driver information
    _loadDriverInfo();
    
    AppLogger.exit('DriverDashboardScreen.initState', tag: 'Driver');
  }
  
  void _initializeSocketConnection() async {
    AppLogger.enter('_initializeSocketConnection', tag: 'Driver');
    try {
      final authService = AuthService();
      final userId = await authService.getUserId();
      
      if (userId != null) {
        AppLogger.info('Connecting socket for driver: $userId', tag: 'Driver');
        
        rideSocketService.connect(
          userId: userId,
          userType: 'driver',
          onRideRequest: (rideData) {
            // Handle ride request
            AppLogger.info('Received ride request in dashboard: ${rideData['id'] ?? rideData['rideId']}', tag: 'Driver');
          }
        );
        
        // Set online status after connection
        Future.delayed(const Duration(seconds: 1), () {
          if (rideSocketService.isConnected) {
            AppLogger.debug('Setting socket status to match app state: ${_rideState.isOnline}', tag: 'Driver');
            // Update driver status if there's a setDriverStatus method
            if (_rideState.isOnline) {
              rideSocketService.socket?.emit('driverOnline', {'driverId': _driverId});
            }
          } else {
            AppLogger.warning('Socket not connected after delay, cannot set status', tag: 'Driver');
          }
        });
      } else {
        AppLogger.warning('Cannot connect socket - userId is null', tag: 'Driver');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Failed to connect socket', tag: 'Driver', error: e, stackTrace: stackTrace);
      _showError('Failed to connect to the server. Please check your internet connection.');
    }
    AppLogger.exit('_initializeSocketConnection', tag: 'Driver');
  }

  Future<void> _initializeSocket() async {
    if (rideSocketService.isConnected) {
      AppLogger.info('Socket already connected', tag: 'Driver');
      return;
    }
    
    try {
      final authService = AuthService();
      final userId = await authService.getUserId();
      
      if (userId == null) {
        _showErrorSnackBar('User ID not found. Please log in again.');
        return;
      }
      
      _driverId = userId;
      
      // Setup socket callbacks
      rideSocketService.onConnectionStatusChanged = (status) {
        AppLogger.info('Socket status: $status', tag: 'Driver');
        if (mounted) {
          setState(() {});
        }
      };
      
      rideSocketService.onRideRequest = (rideData) {
        AppLogger.info('Received ride request: ${jsonEncode(rideData)}', tag: 'Driver');
        rideStateService.onRideRequest(rideData);
      };
      
      // Connect to socket
      rideSocketService.connect(
        userId: userId,
        userType: 'driver',
      );
      
      AppLogger.info('Socket connection initialized', tag: 'Driver');
    } catch (e) {
      AppLogger.error('Failed to initialize socket: $e', tag: 'Driver');
      _showErrorSnackBar('Failed to connect: $e');
    }
  }

  Future<void> _loadDriverInfo() async {
    try {
      final authService = AuthService();
      _driverId = await authService.getUserId() ?? '';
      
      if (_driverId.isEmpty) {
        AppLogger.warning('Driver ID not found', tag: 'Driver');
        return;
      }
      
      AppLogger.info('Driver ID loaded: $_driverId', tag: 'Driver');
      setState(() {}); // Update UI with driver info
    } catch (e) {
      AppLogger.error('Failed to load driver info: $e', tag: 'Driver');
    }
  }

  @override
  void dispose() {
    _rideState.removeListener(_onRideStateChanged);
    super.dispose();
  }

  void _onRideStateChanged() {
    AppLogger.debug('Ride state changed, updating UI', tag: 'Driver');
    if (mounted) {
      setState(() {});
    }
  }

  void _handleLogout(BuildContext context) {
    AppLogger.enter('_handleLogout', tag: 'Driver');
    
    try {
      rideSocketService.disconnect();
      AppLogger.info('Driver socket disconnected for logout', tag: 'Driver');
    } catch (e, stackTrace) {
      AppLogger.warning('Error disconnecting socket during logout', tag: 'Driver', error: e, stackTrace: stackTrace);
    }
    
    Navigator.of(context).pushReplacementNamed('/login');
    AppLogger.info('Navigated to login screen', tag: 'Driver');
    AppLogger.exit('_handleLogout', tag: 'Driver');
  }

  void _toggleOnlineStatus() {
    AppLogger.enter('_toggleOnlineStatus', tag: 'Driver');
    
    // Use the RideStateService to toggle online status
    bool isNowOnline = _rideState.toggleOnline();
    AppLogger.info('Driver toggled online status: ${isNowOnline ? 'ONLINE' : 'OFFLINE'}', tag: 'Driver');
    
    // Also update the socket service with new status if connected
    try {
      if (rideSocketService.isConnected) {
        // Update driver status based on online state
        if (isNowOnline) {
          rideSocketService.socket?.emit('driverOnline', {'driverId': _driverId});
        } else {
          rideSocketService.socket?.emit('driverOffline', {'driverId': _driverId});
        }
        AppLogger.debug('Socket service status updated', tag: 'Driver');
      } else if (isNowOnline) {
        // If we're going online and socket isn't connected, try to connect
        AppLogger.debug('Socket not connected but driver is going online, initializing socket', tag: 'Driver');
        _initializeSocketConnection();
      }
    } catch (e, stackTrace) {
      AppLogger.error('Could not update socket service', tag: 'Driver', error: e, stackTrace: stackTrace);
      _showError('Could not update connection status. Please try again.');
    }
    
    // Show appropriate snackbar
    _showStatusSnackbar(isNowOnline);
    
    AppLogger.exit('_toggleOnlineStatus', tag: 'Driver');
  }
  
  void _showStatusSnackbar(bool isOnline) {
    if (isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You are now ONLINE and accepting rides'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You are now OFFLINE'),
          backgroundColor: Colors.grey.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
  
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    AppLogger.debug('Building DriverDashboardScreen', tag: 'Driver');
    
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: true,
      ),
      drawer: DriverDrawer(
        onLogout: () async {
          try {
            final authService = AuthService();
            await authService.logout();
            rideSocketService.disconnect();
            if (mounted) {
              Navigator.pushNamedAndRemoveUntil(
                context, '/login', (route) => false,
              );
            }
          } catch (e) {
            _showErrorSnackBar('Failed to logout: $e');
          }
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOnlineStatusCard(),
                const SizedBox(height: 24),
                _buildStatisticsCards(),
                const SizedBox(height: 24),
                _buildCurrentRideStatus(),
                const SizedBox(height: 24),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildDebugInfoPanel(), // Debug panel added here
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineStatusCard() {
    return GestureDetector(
      onTap: _toggleOnlineStatus,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _rideState.isOnline 
              ? [Colors.green.shade700, Colors.green.shade900] 
              : [Colors.grey.shade700, Colors.grey.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (_rideState.isOnline ? Colors.green : Colors.grey).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              _rideState.isOnline ? Icons.radio_button_checked : Icons.radio_button_off,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _rideState.isOnline ? 'ONLINE' : 'OFFLINE',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _rideState.isOnline ? 'Ready to accept rides' : 'Tap to go online',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _toggleOnlineStatus,
              style: ElevatedButton.styleFrom(
                foregroundColor: _rideState.isOnline ? Colors.green.shade700 : Colors.grey.shade700,
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _rideState.isOnline ? 'GO OFFLINE' : 'GO ONLINE',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatisticCard(
            'Trips',
            '${_rideState.tripCount}',
            Icons.directions_car,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatisticCard(
            'Earnings',
            '\$${_rideState.currentEarnings.toStringAsFixed(2)}',
            Icons.attach_money,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Colors.white70,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentRideStatus() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.map,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Status',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _rideState.statusText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Trip History',
                  Icons.history,
                  () => Navigator.pushNamed(context, '/trip-history'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Earnings',
                  Icons.account_balance_wallet,
                  () => Navigator.pushNamed(context, '/earnings'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Analytics',
                  Icons.analytics,
                  () => Navigator.pushNamed(context, '/performance-analytics'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  'Documents',
                  Icons.file_copy,
                  () => Navigator.pushNamed(context, '/document-management'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Emergency',
                  Icons.security,
                  () => Navigator.pushNamed(context, '/emergency-safety'),
                ),
              ),
              const Spacer(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: Colors.white70,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDriverStatus() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_rideState.isOnline ? 'You are currently ONLINE' : 'You are currently OFFLINE'),
        backgroundColor: _rideState.isOnline ? Colors.green.shade700 : Colors.grey.shade700,
      ),
    );
  }

  Widget _getStatusIcon() {
    switch (_rideState.currentStatus) {
      case RideStatus.idle:
        return const Icon(Icons.time_to_leave, color: Colors.grey);
      case RideStatus.heading:
        return const Icon(Icons.directions_car, color: Colors.amber);
      case RideStatus.arrived:
        return const Icon(Icons.local_taxi, color: Colors.green);
      case RideStatus.inProgress:
        return const Icon(Icons.directions, color: Colors.blue);
      case RideStatus.completed:
        return const Icon(Icons.check_circle, color: Colors.green);
    }
  }

  String _getStatusText() {
    switch (_rideState.currentStatus) {
      case RideStatus.idle:
        return 'No active ride';
      case RideStatus.heading:
        return 'Heading to pickup';
      case RideStatus.arrived:
        return 'Arrived at pickup';
      case RideStatus.inProgress:
        return 'Ride in progress';
      case RideStatus.completed:
        return 'Ride completed';
    }
  }
  
  // This creates access to the unified socket service
  // We now use rideSocketService directly from main_driver.dart
  
  // Helper method to set driver status
  void _setDriverStatus(bool isOnline) {
    final socket = rideSocketService.socket;
    if (socket != null && socket.connected) {
      socket.emit('setDriverStatus', {
        'isOnline': isOnline,
      });
    }
  }

  Widget _buildDebugInfoPanel() {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black45,
        border: Border.all(color: Colors.grey.shade800),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('🛠 Debug Info', style: TextStyle(color: Colors.grey.shade300, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Socket Connected: ${rideSocketService.isConnected ? '✅' : '❌'}', 
               style: TextStyle(color: rideSocketService.isConnected ? Colors.green : Colors.red)),
          Text('User ID: ${_driverId}', style: TextStyle(color: Colors.grey.shade300)),
          Text('Online Status: ${_isOnline ? 'Online' : 'Offline'}', 
               style: TextStyle(color: _isOnline ? Colors.green : Colors.grey)),
          const SizedBox(height: 5),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  if (rideSocketService.isConnected) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Socket is connected')),
                    );
                  } else {
                    // Attempt to reconnect
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Attempting to reconnect...')),
                    );
                    _initializeSocket();
                  }
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                ),
                child: const Text('Test Connection'),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  _simulateRideRequest();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Test ride request triggered')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                ),
                child: const Text('Test Request'),
              ),
            ],
          ),
          // Debug connection status
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Debug Socket Status: ${rideSocketService.isConnected ? "Connected ✅" : "Disconnected ❌"}',
                  style: TextStyle(
                    color: rideSocketService.isConnected ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    AppLogger.info('Checking socket connection status...', tag: 'Driver');
                    final isConnected = rideSocketService.isConnected;
                    
                    // Check if socket instance exists
                    final hasSocket = rideSocketService.socket != null;
                    
                    AppLogger.info('Socket status: ${isConnected ? "Connected" : "Disconnected"}, Socket instance exists: $hasSocket', tag: 'Driver');
                    
                    // Show in UI
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Socket status: ${isConnected ? "Connected ✅" : "Disconnected ❌"}, Socket instance: ${hasSocket ? "Available ✅" : "Missing ❌"}'),
                        duration: const Duration(seconds: 5),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Check Socket Events'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    // Emit test ride request event to self for testing
                    AppLogger.info('Emitting test ride request to self', tag: 'Driver');
                    rideSocketService.socket?.emit('request_ride', {
                      'rideId': 'test-${DateTime.now().millisecondsSinceEpoch}',
                      'pickup': 'Test Pickup Location',
                      'dropoff': 'Test Dropoff Location',
                      'riderId': 'test-rider',
                      'timestamp': DateTime.now().millisecondsSinceEpoch,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Test Emit Ride Request'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  void _simulateRideRequest() {
    AppLogger.enter('_simulateRideRequest', tag: 'Driver');
    
    final testRideData = {
      'rideId': 'test-${DateTime.now().millisecondsSinceEpoch}',
      'pickupLocation': 'Test Pickup Location',
      'dropoffLocation': 'Test Dropoff Location',
      'lat': 33.315,
      'lng': 44.366,
      'dropoffLat': 33.325,
      'dropoffLng': 44.376,
      'riderId': 'test-rider-id',
      'riderName': 'Test Rider',
      'estimatedFare': '10.00',
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    AppLogger.info('Simulating ride request: ${jsonEncode(testRideData)}', tag: 'Driver');
    
    // Process through ride state service
    rideStateService.onRideRequest(testRideData);
    
    // Show the dialog manually
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'New Ride Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pickup: ${testRideData['pickupLocation']}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Dropoff: ${testRideData['dropoffLocation']}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () {
                        try {
                          AppLogger.info('Driver rejecting test ride', tag: 'Driver');
                          Navigator.of(dialogContext).pop();
                        } catch (e) {
                          AppLogger.error('❌ Error rejecting test ride: $e', tag: 'Driver');
                        }
                      }, 
                      child: const Text('Reject'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () {
                        try {
                          AppLogger.info('Driver accepting test ride', tag: 'Driver');
                          Navigator.of(dialogContext).pop();
                          
                          // Save current ride ID
                          rideStateService.currentRideId = testRideData['rideId']?.toString();
                          
                          // Navigate to ride tracking screen
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EnhancedRideTrackingScreen(rideData: testRideData),
                            ),
                          );
                        } catch (e) {
                          AppLogger.error('❌ Error accepting test ride: $e', tag: 'Driver');
                          _showErrorSnackBar('Failed to accept ride: $e');
                        }
                      },
                      child: const Text('Accept'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
          rideData: testRideData,
          onAccept: () {
            try {
              AppLogger.info('Driver accepting test ride', tag: 'Driver');
              Navigator.of(dialogContext).pop();

              // Save current ride ID
              rideStateService.currentRideId = testRideData['rideId']?.toString();
              
              // Navigate to ride tracking screen
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EnhancedRideTrackingScreen(rideData: testRideData),
                ),
              );
            } catch (e) {
              AppLogger.error('❌ Error accepting test ride: $e', tag: 'Driver');
              _showErrorSnackBar('Failed to accept ride: $e');
            }
      },
    );
    
    AppLogger.exit('_simulateRideRequest', tag: 'Driver');
  }
}
