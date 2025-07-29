// lib/features/rider/widgets/rider_drawer.dart
import 'package:flutter/material.dart';

class RiderDrawer extends StatelessWidget {
  final VoidCallback onLogout;
  const RiderDrawer({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF121212),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black87, Colors.grey],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 35, color: Colors.black),
                ),
                SizedBox(height: 12),
                Text(
                  'Ahmed Ali',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'ahmed.ali@example.com',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildItem(
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => Navigator.pushNamed(context, '/rider-dashboard'),
          ),
          _buildItem(
            icon: Icons.local_taxi,
            title: 'Book a Ride',
            onTap: () => Navigator.pop(context),
          ),
          _buildItem(
            icon: Icons.history,
            title: 'Ride History',
            onTap: () => Navigator.pushNamed(context, '/ride-history'),
          ),
          _buildItem(
            icon: Icons.payment,
            title: 'Payment Methods',
            onTap: () => Navigator.pushNamed(context, '/payment-methods'),
          ),
          _buildItem(
            icon: Icons.account_balance_wallet,
            title: 'Digital Wallet',
            onTap: () => Navigator.pushNamed(context, '/digital-wallet'),
          ),
          _buildItem(
            icon: Icons.people,
            title: 'Refer & Earn',
            onTap: () => Navigator.pushNamed(context, '/referral-system'),
          ),
          _buildItem(
            icon: Icons.notifications,
            title: 'Notifications',
            onTap: () => Navigator.pushNamed(context, '/notifications'),
          ),
          const Divider(color: Colors.grey),
          _buildItem(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () => Navigator.pushNamed(context, '/rider-settings'),
          ),
          const Divider(color: Colors.grey),
          _buildItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {
              Navigator.pop(context);
              onLogout();
            },
          ),
        ],
      ),
    );
  }

  ListTile _buildItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}