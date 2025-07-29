import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import "../../../utils/color_extensions.dart";

class RiderSettingsScreen extends StatefulWidget {
  const RiderSettingsScreen({Key? key}) : super(key: key);

  @override
  State<RiderSettingsScreen> createState() => _RiderSettingsScreenState();
}

class _RiderSettingsScreenState extends State<RiderSettingsScreen> {
  bool _receiveNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _shareLocationEnabled = true;
  bool _autoRequestEnabled = false;
  bool _darkModeEnabled = true;
  String _preferredLanguage = 'English';
  String _defaultPaymentMethod = 'Cash';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: const CustomAppBar(title: 'Rider Settings'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Notifications'),
            _buildGlassyCard([
              _buildSwitchTile(
                'Receive Notifications',
                'Get notified about ride updates',
                _receiveNotifications,
                (value) => setState(() => _receiveNotifications = value),
                Icons.notifications,
              ),
              _buildSwitchTile(
                'Sound Alerts',
                'Play sound for important updates',
                _soundEnabled,
                (value) => setState(() => _soundEnabled = value),
                Icons.volume_up,
              ),
              _buildSwitchTile(
                'Vibration',
                'Vibrate for notifications',
                _vibrationEnabled,
                (value) => setState(() => _vibrationEnabled = value),
                Icons.vibration,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Ride Preferences'),
            _buildGlassyCard([
              _buildSwitchTile(
                'Share Live Location',
                'Share location with family during rides',
                _shareLocationEnabled,
                (value) => setState(() => _shareLocationEnabled = value),
                Icons.location_on,
              ),
              _buildSwitchTile(
                'Auto Request Nearest Driver',
                'Automatically request the closest driver',
                _autoRequestEnabled,
                (value) => setState(() => _autoRequestEnabled = value),
                Icons.auto_mode,
              ),
              const Divider(color: Colors.white24),
              _buildDropdownTile(
                'Default Payment Method',
                _defaultPaymentMethod,
                ['Cash', 'Credit Card', 'Zain Cash', 'Digital Wallet'],
                (value) => setState(() => _defaultPaymentMethod = value!),
                Icons.payment,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('App Settings'),
            _buildGlassyCard([
              _buildDropdownTile(
                'Language',
                _preferredLanguage,
                ['English', 'Arabic', 'Kurdish', 'Hindi'],
                (value) => setState(() => _preferredLanguage = value!),
                Icons.language,
              ),
              const Divider(color: Colors.white24),
              _buildSwitchTile(
                'Dark Mode',
                'Use dark theme',
                _darkModeEnabled,
                (value) => setState(() => _darkModeEnabled = value),
                Icons.dark_mode,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Account & Privacy'),
            _buildGlassyCard([
              _buildActionTile(
                'Privacy Settings',
                'Manage your privacy preferences',
                Icons.privacy_tip,
                () => _showPrivacySettings(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Data & Storage',
                'Manage app data and cache',
                Icons.storage,
                () => _showDataSettings(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Emergency Contacts',
                'Add emergency contacts for safety',
                Icons.emergency,
                () => _showEmergencyContacts(),
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Support'),
            _buildGlassyCard([
              _buildActionTile(
                'Help Center',
                'Get help and find answers',
                Icons.help,
                () => _showHelpCenter(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Contact Support',
                'Reach out to our support team',
                Icons.support_agent,
                () => _contactSupport(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Rate Our App',
                'Share your feedback',
                Icons.star,
                () => _rateApp(),
              ),
            ]),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildGlassyCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlphaValue(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70),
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
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Colors.white30,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.grey.withAlphaValue(0.3),
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String currentValue,
    List<String> options,
    ValueChanged<String?> onChanged,
    IconData icon,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: DropdownButton<String>(
        value: currentValue,
        onChanged: onChanged,
        dropdownColor: const Color(0xFF2A2A2A),
        style: const TextStyle(color: Colors.white),
        underline: Container(),
        items: options.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70),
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
          fontSize: 12,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Colors.white30,
        size: 16,
      ),
      onTap: onTap,
    );
  }

  void _showPrivacySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Privacy Settings',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Configure your privacy preferences here.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDataSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Data & Storage',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Manage your app data and clear cache if needed.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Clear Cache', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEmergencyContacts() {
    Navigator.pushNamed(context, '/emergency-help');
  }

  void _showHelpCenter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Help Center',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Find answers to frequently asked questions and get help.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Contact Support',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Email: support@ahmedtaxi.com\nPhone: +964 xxx xxxx',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _rateApp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for your feedback!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
