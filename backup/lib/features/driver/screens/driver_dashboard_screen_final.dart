import 'package:flutter/material.dart';
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import 'package:ahmed_taxi_clean/features/driver/widgets/driver_drawer.dart';
import '../services/ride_state_service_fixed_complete.dart';
import '../../../utils/color_extensions.dart';
import '../../../main_driver.dart';
import '../../../features/auth/services/auth_service.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../theme/app_theme_fixed.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  final RideStateService _rideState = RideStateService();

  @override
  void initState() {
    super.initState();
    AppLogger.debug('DriverDashboardScreen.initState', tag: 'Driver');
    
    // Listen to ride state changes
    _rideState.addListener(_onRideStateChanged);
    AppLogger.debug('Driver current online status: ${_rideState.isOnline}', tag: 'Driver');
    
    // Connect the socket if we're online
    if (_rideState.isOnline && !driverSocketService.isConnected) {
      _initializeSocketConnection();
    } else {
      AppLogger.debug('Socket connection skipped. Online: ${_rideState.isOnline}, Already connected: ${driverSocketService.isConnected}', tag: 'Driver');
    }
  }
  
  void _initializeSocketConnection() async {
    try {
      final authService = AuthService();
      final userId = await authService.getUserId();
      
      if (userId != null) {
        AppLogger.debug('Connecting socket for driver: $userId', tag: 'Driver');
        
        driverSocketService.connect(
          driverId: userId,
          onRideRequest: (rideData) {
            // Handle ride request
            AppLogger.debug('Received ride request in dashboard: ${rideData['id']}', tag: 'Driver');
          }
        );
        
        // Set online status after connection
        Future.delayed(const Duration(seconds: 1), () {
          if (driverSocketService.isConnected) {
            AppLogger.debug('Setting socket status to match app state: ${_rideState.isOnline}', tag: 'Driver');
            driverSocketService.setDriverStatus(_rideState.isOnline);
          } else {
            AppLogger.warning('Socket not connected after delay, cannot set status', tag: 'Driver');
          }
        });
      } else {
        AppLogger.warning('Cannot connect socket - userId is null', tag: 'Driver');
      }
    } catch (e) {
      AppLogger.error('Failed to connect socket: $e', tag: 'Driver');
      _showError('Failed to connect to the server. Please check your internet connection.');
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
    try {
      driverSocketService.disconnect();
      AppLogger.debug('Driver socket disconnected for logout', tag: 'Driver');
    } catch (e) {
      AppLogger.warning('Error disconnecting socket during logout: $e', tag: 'Driver');
    }
    
    Navigator.of(context).pushReplacementNamed('/login');
    AppLogger.debug('Navigated to login screen', tag: 'Driver');
  }

  void _toggleOnlineStatus() {
    AppLogger.debug('_toggleOnlineStatus', tag: 'Driver');
    
    // Use the RideStateService to toggle online status
    bool isNowOnline = _rideState.toggleOnline();
    AppLogger.debug('Driver toggled online status: ${isNowOnline ? 'ONLINE' : 'OFFLINE'}', tag: 'Driver');
    
    // Also update the socket service with new status if connected
    try {
      if (driverSocketService.isConnected) {
        driverSocketService.setDriverStatus(isNowOnline);
        AppLogger.debug('Socket service status updated', tag: 'Driver');
      } else if (isNowOnline) {
        // If we're going online and socket isn't connected, try to connect
        AppLogger.debug('Socket not connected but driver is going online, initializing socket', tag: 'Driver');
        _initializeSocketConnection();
      }
    } catch (e) {
      AppLogger.error('Could not update socket service: $e', tag: 'Driver');
      _showError('Could not update connection status. Please try again.');
    }
    
    // Show appropriate snackbar
    _showStatusSnackbar(isNowOnline);
  }
  
  void _showStatusSnackbar(bool isOnline) {
    if (isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You are now ONLINE and accepting rides'),
          backgroundColor: AppTheme.successColor,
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
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: CustomAppBar(
        title: 'Driver Dashboard',
        automaticallyImplyLeading: true,
      ),
      drawer: DriverDrawer(onLogout: () => _handleLogout(context)),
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
              color: (_rideState.isOnline ? Colors.green : Colors.grey).withAlphaValue(0.3),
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
                    color: Colors.white.withAlphaValue(0.8),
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
            color: Colors.black.withAlphaValue(0.2),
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
              color: Colors.white.withAlphaValue(0.1),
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
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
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
            color: Colors.white.withAlphaValue(0.05),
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
}
