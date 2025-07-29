import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import 'package:ahmed_taxi_clean/features/driver/widgets/driver_drawer.dart';
import '../../../utils/color_extensions.dart';
import '../../../main_driver.dart';  // Using the main driver file
import '../../../features/auth/services/auth_service.dart';
import '../../../utils/app_logger_fixed.dart';  // Use the fixed logger
import '../../../theme/app_theme_fixed.dart';  // Use the fixed theme
import 'driver_socket_diagnostic_screen.dart';
import 'socket_debug_screen.dart';

class DriverDashboardScreenFixed extends StatefulWidget {
  const DriverDashboardScreenFixed({super.key});

  @override
  State<DriverDashboardScreenFixed> createState() => _DriverDashboardScreenFixedState();
}

class _DriverDashboardScreenFixedState extends State<DriverDashboardScreenFixed> {
  bool _isOnline = false;
  bool _isLoading = true;
  String _connectionStatus = 'Initializing...';
  
  @override
  void initState() {
    super.initState();
    AppLogger.debug('DriverDashboardScreenFixed.initState', tag: 'Driver');
    
    // Get the saved online status
    _isOnline = rideStateService.isOnline;
    
    // Set up socket status listener
    rideSocketService.onConnectionStatusChanged = (status) {
      if (mounted) {
        setState(() {
          _connectionStatus = status;
        });
      }
    };
    
    // Initialize socket connection
    _initializeSocketConnection();
  }
  
  void _initializeSocketConnection() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      final authService = AuthService();
      final userId = await authService.getUserId();
      
      if (userId != null) {
        AppLogger.debug('Connecting socket for driver: $userId', tag: 'Driver');
        
        // The socket connection is already initialized in main_driver.dart
        // Here we're just making sure it's active and setting the proper status
        if (!rideSocketService.isConnected) {
          rideSocketService.connect(
            userId: userId,
            userType: 'driver',
            onRideRequest: (rideData) {
              // This won't be called because the main_driver.dart already
              // has a global handler, but we include it for safety
              AppLogger.debug('Received ride request in dashboard: ${rideData['id']}', tag: 'Driver');
            }
          );
        }
        
        // Set online status after connection
        Future.delayed(const Duration(seconds: 2), () {
          if (rideSocketService.isConnected) {
            AppLogger.debug('Setting socket status to match app state: $_isOnline', tag: 'Driver');
            if (_isOnline) {
              rideSocketService.socket?.emit('driverOnline', {'driverId': userId});
            } else {
              rideSocketService.socket?.emit('driverOffline', {'driverId': userId});
            }
            rideStateService.setOnlineStatus(_isOnline);
          } else {
            AppLogger.warning('Socket not connected after delay, cannot set status', tag: 'Driver');
          }
          
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        });
      } else {
        AppLogger.warning('Cannot connect socket - userId is null', tag: 'Driver');
        if (mounted) {
          setState(() {
            _isLoading = false;
            _connectionStatus = 'Not logged in';
          });
        }
      }
    } catch (e) {
      AppLogger.error('Failed to connect socket', tag: 'Driver', error: e);
      if (mounted) {
        setState(() {
          _isLoading = false;
          _connectionStatus = 'Error: $e';
        });
      }
      _showError('Failed to connect to the server. Please check your internet connection.');
    }
  }

  void _toggleOnlineStatus() {
    setState(() {
      _isOnline = !_isOnline;
    });
    
    AppLogger.info('Driver toggled status to: ${_isOnline ? "Online" : "Offline"}', tag: 'Driver');
    
    // Update the socket service status
    if (_isOnline) {
      rideSocketService.socket?.emit('driverOnline', {'driverId': rideSocketService.userId});
    } else {
      rideSocketService.socket?.emit('driverOffline', {'driverId': rideSocketService.userId});
    }
    
    // Update ride state service
    rideStateService.setOnlineStatus(_isOnline);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('You are now ${_isOnline ? 'Online' : 'Offline'}'),
        backgroundColor: _isOnline ? Colors.green : Colors.grey,
      ),
    );
  }
  
  void _openDiagnosticScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const DriverSocketDiagnosticScreen(),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Driver Dashboard',
        showBackButton: false,
      ),
      drawer: DriverDrawer(onLogout: () {
        // Provide a dummy logout handler
        AppLogger.debug('Logout initiated from DriverDashboardScreenFixed', tag: 'Driver');
        // Could implement actual logout here if needed
      }),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Driver Status',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Switch(
                                    value: _isOnline,
                                    onChanged: (_) => _toggleOnlineStatus(),
                                    activeColor: AppThemeFixed.colors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    _isOnline ? Icons.circle : Icons.circle_outlined,
                                    color: _isOnline ? Colors.green : Colors.grey,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isOnline ? 'Online' : 'Offline',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: _isOnline ? Colors.green : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    rideSocketService.isConnected
                                        ? Icons.wifi
                                        : Icons.wifi_off,
                                    color: rideSocketService.isConnected
                                        ? Colors.green
                                        : Colors.red,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Socket: $_connectionStatus',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: rideSocketService.isConnected
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Socket Diagnostic Button
                      InkWell(
                        onTap: _openDiagnosticScreen,
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: AppThemeFixed.colors.secondaryLight,
                          child: const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(Icons.bug_report, size: 24),
                                SizedBox(width: 12),
                                Text(
                                  'Socket Diagnostics',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Spacer(),
                                Icon(Icons.arrow_forward_ios, size: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Advanced Socket Debug Tool
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SocketDebugScreen(),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.deepOrange.shade100,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Icon(Icons.developer_mode, size: 24, color: Colors.deepOrange.shade700),
                                const SizedBox(width: 12),
                                Text(
                                  'Advanced Socket Debug',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange.shade800,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.deepOrange.shade700),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Information Text
                      Text(
                        '• Go online to start receiving ride requests\n'
                        '• The socket diagnostics tool can help troubleshoot connection issues\n'
                        '• Make sure you have a stable internet connection',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status Indicator at Bottom
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: _isOnline ? Colors.green.withOpacity(0.8) : Colors.grey.withOpacity(0.8),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      _isOnline ? 'You are currently ONLINE' : 'You are currently OFFLINE',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
