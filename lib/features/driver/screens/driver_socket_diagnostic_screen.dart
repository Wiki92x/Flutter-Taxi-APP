import 'package:flutter/material.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../theme/app_theme_fixed.dart';
import '../../../services/ride_socket_service.dart';  // Using unified service
import '../../../main_driver.dart';  // Using the main driver file
import '../../../features/auth/services/auth_service.dart';

/// A diagnostic screen to help debug socket connection issues
class DriverSocketDiagnosticScreen extends StatefulWidget {
  const DriverSocketDiagnosticScreen({super.key});

  @override
  State<DriverSocketDiagnosticScreen> createState() => _DriverSocketDiagnosticScreenState();
}

class _DriverSocketDiagnosticScreenState extends State<DriverSocketDiagnosticScreen> {
  bool _isConnected = false;
  String _connectionStatus = 'Unknown';
  String _driverId = '';
  List<String> _logs = [];
  
  @override
  void initState() {
    super.initState();
    _fetchDriverId();
    _checkConnectionStatus();
    
    // Setup connection status listener
    rideSocketService.onConnectionStatusChanged = (status) {
      AppLogger.debug('Connection status changed: $status', tag: 'SocketDiagnostic');
      if (mounted) {
        setState(() {
          _connectionStatus = status;
          _addLog('Connection status: $status');
        });
      }
    };
    
    // Setup error listener
    rideSocketService.onError = (error) {
      AppLogger.error('Socket error: $error', tag: 'SocketDiagnostic');
      if (mounted) {
        setState(() {
          _addLog('ERROR: $error');
        });
      }
    };
  }
  
  Future<void> _fetchDriverId() async {
    try {
      final authService = AuthService();
      final userId = await authService.getUserId();
      if (userId != null) {
        setState(() {
          _driverId = userId;
          _addLog('Driver ID: $userId');
        });
      } else {
        _addLog('WARNING: Could not get driver ID');
      }
    } catch (e) {
      _addLog('ERROR: Failed to get driver ID: $e');
    }
  }
  
  void _checkConnectionStatus() {
    final isConnected = rideSocketService.isConnected;
    setState(() {
      _isConnected = isConnected;
      _connectionStatus = isConnected ? 'Connected' : 'Disconnected';
      _addLog('Connection check: ${isConnected ? 'Connected' : 'Disconnected'}');
    });
  }
  
  void _connect() async {
    if (_driverId.isEmpty) {
      await _fetchDriverId();
      if (_driverId.isEmpty) {
        _addLog('ERROR: Cannot connect - No driver ID available');
        return;
      }
    }
    
    _addLog('Connecting as driver: $_driverId');
    
    rideSocketService.connect(
      driverId: _driverId,
      onRideRequest: (rideData) {
        AppLogger.info('Received ride request in diagnostic screen', tag: 'SocketDiagnostic');
        _addLog('RIDE REQUEST: ${rideData['id']}');
      },
    );
  }
  
  void _disconnect() {
    _addLog('Disconnecting socket');
    rideSocketService.disconnect();
    _checkConnectionStatus();
  }
  
  void _toggleOnlineStatus(bool isOnline) {
    if (!_isConnected) {
      _addLog('ERROR: Cannot change status - Not connected');
      return;
    }
    
    _addLog('Setting driver status: ${isOnline ? 'ONLINE' : 'OFFLINE'}');
    // Note: Using rideSocketService instead of driverSocketService
    // The unified service might not have setDriverStatus method directly
    if (isOnline) {
      rideSocketService.socket?.emit('driverOnline', {'driverId': rideSocketService.userId});
    } else {
      rideSocketService.socket?.emit('driverOffline', {'driverId': rideSocketService.userId});
    }
  }
  
  void _requestDiagnostics() {
    if (!_isConnected) {
      _addLog('ERROR: Cannot request diagnostics - Not connected');
      return;
    }
    
    _addLog('Requesting diagnostics from server');
    // The unified service might not have requestDiagnostics method directly
    // We'll implement the core functionality directly
    if (rideSocketService.socket != null && rideSocketService.isConnected) {
      // Request active drivers list
      rideSocketService.socket?.emit('get_active_drivers', {'driverId': rideSocketService.userId});
      
      // Request driver status
      rideSocketService.socket?.emit('get_driver_status', {'driverId': rideSocketService.userId});
      
      // Request pending rides
      rideSocketService.socket?.emit('get_pending_rides', {'driverId': rideSocketService.userId});
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Diagnostic requests sent'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
  
  void _addLog(String log) {
    setState(() {
      final timestamp = DateTime.now().toString().substring(11, 19); // HH:MM:SS
      _logs.insert(0, '[$timestamp] $log');
      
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Socket Diagnostic'),
        backgroundColor: AppThemeFixed.colors.primary,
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
            child: Row(
              children: [
                Icon(
                  _isConnected ? Icons.check_circle : Icons.error_outline,
                  color: _isConnected ? Colors.green : Colors.red,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status: $_connectionStatus',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isConnected ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                      if (_driverId.isNotEmpty) Text('Driver ID: $_driverId'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Control buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.power_settings_new),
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
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.online_prediction),
                      label: const Text('Go Online'),
                      onPressed: !_isConnected ? null : () => _toggleOnlineStatus(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.offline_bolt),
                      label: const Text('Go Offline'),
                      onPressed: !_isConnected ? null : () => _toggleOnlineStatus(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.bug_report),
                  label: const Text('Request Diagnostics'),
                  onPressed: !_isConnected ? null : _requestDiagnostics,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeFixed.colors.secondary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Logs header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Connection Logs',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.delete),
                  label: const Text('Clear'),
                  onPressed: _clearLogs,
                ),
              ],
            ),
          ),
          
          // Logs list
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _logs.isEmpty
                  ? const Center(child: Text('No logs yet'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(8),
                      itemCount: _logs.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        final isError = log.contains('ERROR');
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            log,
                            style: TextStyle(
                              fontSize: 12,
                              color: isError ? Colors.red : null,
                              fontWeight: isError ? FontWeight.bold : null,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
