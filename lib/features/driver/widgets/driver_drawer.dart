import 'package:flutter/material.dart';

class DriverDrawer extends StatelessWidget {
  final VoidCallback? onLogout;

  const DriverDrawer({Key? key, this.onLogout}) : super(key: key);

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
            child: Text(
              'Driver Menu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _buildItem(
            icon: Icons.home,
            title: 'Home',
            onTap: () => Navigator.pushNamed(context, '/driver-home'),
          ),
          _buildItem(
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => Navigator.pushNamed(context, '/driver-dashboard'),
          ),
          _buildItem(
            icon: Icons.person,
            title: 'Profile',
            onTap: () => Navigator.pushNamed(context, '/driver-profile'),
          ),
          _buildItem(
            icon: Icons.history,
            title: 'Trip History',
            onTap: () => Navigator.pushNamed(context, '/trip-history'),
          ),
          _buildItem(
            icon: Icons.account_balance_wallet,
            title: 'Earnings',
            onTap: () => Navigator.pushNamed(context, '/earnings'),
          ),
          _buildItem(
            icon: Icons.analytics,
            title: 'Performance Analytics',
            onTap: () => Navigator.pushNamed(context, '/performance-analytics'),
          ),
          _buildItem(
            icon: Icons.file_copy,
            title: 'Documents',
            onTap: () => Navigator.pushNamed(context, '/document-management'),
          ),
          _buildItem(
            icon: Icons.security,
            title: 'Emergency & Safety',
            onTap: () => Navigator.pushNamed(context, '/emergency-safety'),
          ),
          const Divider(color: Colors.grey),
          _buildItem(
            icon: Icons.settings,
            title: 'Settings',
            onTap: () => Navigator.pushNamed(context, '/driver-settings'),
          ),
          // Special handling for logout since it's optional
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: const Text('Logout', 
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
            onTap: onLogout ?? () {},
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