import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import "../../../utils/color_extensions.dart";
import '../widgets/rider_drawer.dart';
import '../services/notification_service.dart';
import '../services/ride_integration_service.dart';
import 'ride_booking_screen.dart';
import 'ride_history_screen.dart';
import 'rider_profile_screen.dart';
import 'payment_methods_screen.dart';
import '../../../services/auth_firebase_adapter.dart';

class RiderDashboardScreen extends StatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  final NotificationService _notificationService = NotificationService();
  final RideIntegrationService _rideIntegration = RideIntegrationService();
  int _notificationCount = 0;

  @override
  void initState() {
    super.initState();
    print('🚕 RiderDashboardScreen initialized');
    _notificationService.initializeSampleNotifications();
    _notificationCount = _notificationService.unreadCount;
    _notificationService.addListener(_updateNotificationCount);
  }

  @override
  void dispose() {
    _notificationService.removeListener(_updateNotificationCount);
    super.dispose();
  }

  void _updateNotificationCount() {
    if (mounted) {
      setState(() {
        _notificationCount = _notificationService.unreadCount;
      });
    }
  }

  void _handleLogout() async {
    try {
      // Import the auth service
      final authService = AuthFirebaseAdapter();
      await authService.logout();
      
      // Navigate back to login screen and clear all previous routes
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context, 
          '/login',
          (route) => false, // Remove all previous routes
        );
      }
    } catch (e) {
      // Show error if logout fails
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: CustomAppBar(
        title: 'Rider Dashboard',
        automaticallyImplyLeading: false, // Hide back button since this is initial route
        showBackButton: false, // Explicitly hide back button
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    _notificationCount > 0 ? _notificationCount.toString() : '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      drawer: RiderDrawer(onLogout: _handleLogout),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                _buildWelcomeSection(),
                
                const SizedBox(height: 24),
                
                // Quick Actions
                _buildQuickActions(context),
                
                const SizedBox(height: 24),
                
                // Phase 3 Advanced Features
                _buildAdvancedFeaturesSection(context),
                
                const SizedBox(height: 24),
                
                // Demo Section for Phase 2 Features
                _buildDemoSection(),
                
                const SizedBox(height: 24),
                
                // Recent Activity
                _buildRecentActivity(),
              ],
            ),
          ),
        ),
      ),
      // Debug: Add a floating action button for easy logout testing (remove in production)
      floatingActionButton: FloatingActionButton(
        onPressed: _handleLogout,
        backgroundColor: Colors.red,
        child: const Icon(Icons.logout, color: Colors.white),
        tooltip: 'Logout (Debug)',
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade900, Colors.black87],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 35, color: Colors.black),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ahmed Ali',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlphaValue(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '4.9 ⭐ Rating',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Book a Ride',
                Icons.local_taxi,
                Colors.blue,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RideBookingScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Ride History',
                Icons.history,
                Colors.purple,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RideHistoryScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Payment',
                Icons.payment,
                Colors.green,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Profile',
                Icons.person,
                Colors.white70,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RiderProfileScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withAlphaValue(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlphaValue(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedFeaturesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Advanced Features',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Digital Wallet',
                Icons.account_balance_wallet,
                Colors.green,
                () => Navigator.pushNamed(context, '/digital-wallet'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Refer & Earn',
                Icons.people,
                Colors.purple,
                () => Navigator.pushNamed(context, '/referral-system'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDemoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Phase 2 Demo Features',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Test Ride Flow',
                Icons.play_arrow,
                Colors.orange,
                () => _rideIntegration.simulateRideFlow(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Send Promo',
                Icons.local_offer,
                Colors.yellow,
                () => _rideIntegration.sendPromotionalNotifications(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Test Rating',
                Icons.star,
                Colors.green,
                () => _showRatingDemo(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Emergency Test',
                Icons.warning,
                Colors.red,
                () => _rideIntegration.triggerEmergencyAlert(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showRatingDemo(BuildContext context) {
    Navigator.pushNamed(
      context,
      '/ride-rating',
      arguments: {
        'id': 'demo_ride_${DateTime.now().millisecondsSinceEpoch}',
        'driverName': 'Ahmed Al-Rashid',
        'driverRating': 4.8,
        'vehicleModel': 'Toyota Prius',
        'plateNumber': 'AB1234',
        'pickup': 'Al-Mansour District, Baghdad',
        'dropoff': 'Zayouna District, Baghdad',
        'fare': '8,500 IQD',
        'distance': '12.5 km',
        'duration': '18 min',
      },
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            children: [
              _buildActivityItem(
                'Last ride completed',
                'Dubai Mall → Airport',
                '\$15.75',
                Icons.check_circle,
                Colors.green,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String title, String subtitle, String trailing, IconData icon, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: Colors.white60,
        ),
      ),
      trailing: Text(
        trailing,
        style: const TextStyle(
          color: Colors.white70,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}