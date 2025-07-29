import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";

class DriverSettingsScreen extends StatefulWidget {
  const DriverSettingsScreen({Key? key}) : super(key: key);

  @override
  State<DriverSettingsScreen> createState() => _DriverSettingsScreenState();
}

class _DriverSettingsScreenState extends State<DriverSettingsScreen> {
  bool _receiveNotifications = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _autoAcceptEnabled = false;
  bool _offlineModeEnabled = false;
  bool _darkModeEnabled = true;
  double _autoAcceptRadius = 2.0; // km
  int _maxTripsPerDay = 20;
  String _preferredLanguage = 'English';
  String _distanceUnit = 'Kilometers';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Notifications'),
            _buildGlassyCard([
              _buildSwitchTile(
                'Receive Notifications',
                'Get notified about new ride requests',
                _receiveNotifications,
                (value) => setState(() => _receiveNotifications = value),
                Icons.notifications,
              ),
              _buildSwitchTile(
                'Sound Alerts',
                'Play sound for ride requests',
                _soundEnabled,
                (value) => setState(() => _soundEnabled = value),
                Icons.volume_up,
              ),
              _buildSwitchTile(
                'Vibration',
                'Vibrate for ride requests',
                _vibrationEnabled,
                (value) => setState(() => _vibrationEnabled = value),
                Icons.vibration,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Ride Preferences'),
            _buildGlassyCard([
              _buildSwitchTile(
                'Auto Accept Rides',
                'Automatically accept rides within radius',
                _autoAcceptEnabled,
                (value) => setState(() => _autoAcceptEnabled = value),
                Icons.auto_mode,
              ),
              if (_autoAcceptEnabled) ...[
                const Divider(color: Colors.white24),
                _buildSliderTile(
                  'Auto Accept Radius',
                  '${_autoAcceptRadius.toStringAsFixed(1)} km',
                  _autoAcceptRadius,
                  1.0,
                  10.0,
                  (value) => setState(() => _autoAcceptRadius = value),
                  Icons.radar,
                ),
              ],
              const Divider(color: Colors.white24),
              _buildSliderTile(
                'Max Trips Per Day',
                '$_maxTripsPerDay trips',
                _maxTripsPerDay.toDouble(),
                5.0,
                50.0,
                (value) => setState(() => _maxTripsPerDay = value.round()),
                Icons.trip_origin,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('App Settings'),
            _buildGlassyCard([
              _buildDropdownTile(
                'Language',
                _preferredLanguage,
                ['English', 'Arabic', 'Urdu', 'Hindi'],
                (value) => setState(() => _preferredLanguage = value!),
                Icons.language,
              ),
              const Divider(color: Colors.white24),
              _buildDropdownTile(
                'Distance Unit',
                _distanceUnit,
                ['Kilometers', 'Miles'],
                (value) => setState(() => _distanceUnit = value!),
                Icons.straighten,
              ),
              const Divider(color: Colors.white24),
              _buildSwitchTile(
                'Dark Mode',
                'Use dark theme',
                _darkModeEnabled,
                (value) => setState(() => _darkModeEnabled = value),
                Icons.dark_mode,
              ),
              const Divider(color: Colors.white24),
              _buildSwitchTile(
                'Offline Mode',
                'Work without internet (limited features)',
                _offlineModeEnabled,
                (value) => setState(() => _offlineModeEnabled = value),
                Icons.offline_bolt,
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Account & Data'),
            _buildGlassyCard([
              _buildActionTile(
                'Clear Cache',
                'Free up storage space',
                Icons.cleaning_services,
                () => _showClearCacheDialog(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Export Data',
                'Download your trip and earnings data',
                Icons.download,
                () => _showExportDataDialog(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Privacy Policy',
                'Read our privacy policy',
                Icons.privacy_tip,
                () => _showPrivacyPolicy(),
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Terms of Service',
                'Read terms and conditions',
                Icons.description,
                () => _showTermsOfService(),
              ),
            ]),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Danger Zone'),
            _buildGlassyCard([
              _buildActionTile(
                'Reset Settings',
                'Reset all settings to default',
                Icons.restore,
                () => _showResetSettingsDialog(),
                isDestructive: true,
              ),
              const Divider(color: Colors.white24),
              _buildActionTile(
                'Delete Account',
                'Permanently delete your account',
                Icons.delete_forever,
                () => _showDeleteAccountDialog(),
                isDestructive: true,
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

  Widget _buildSliderTile(
    String title,
    String value,
    double currentValue,
    double min,
    double max,
    ValueChanged<double> onChanged,
    IconData icon,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
      subtitle: Slider(
        value: currentValue,
        min: min,
        max: max,
        divisions: ((max - min) * (currentValue > 10 ? 1 : 10)).round(),
        onChanged: onChanged,
        activeColor: Colors.white,
        inactiveColor: Colors.white30,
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
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.white70,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: isDestructive ? Colors.red.withAlphaValue(0.7) : Colors.white60,
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: isDestructive ? Colors.red : Colors.white30,
        size: 16,
      ),
      onTap: onTap,
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Clear Cache',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will clear all cached data including offline maps and temporary files. Continue?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showExportDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Export Data',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Your trip history and earnings data will be exported as a CSV file. Continue?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data export started. Check downloads folder.'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Export', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFF101010),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: const Text('Privacy Policy', style: TextStyle(color: Colors.white)),
          ),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Text(
                'Privacy Policy content would go here...\n\nThis is a placeholder for the actual privacy policy content.',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showTermsOfService() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFF101010),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: const Text('Terms of Service', style: TextStyle(color: Colors.white)),
          ),
          body: const Padding(
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Text(
                'Terms of Service content would go here...\n\nThis is a placeholder for the actual terms and conditions.',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showResetSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Reset Settings',
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          'This will reset all your preferences to default values. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetAllSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings reset to default'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Delete Account',
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          'This will permanently delete your account and all associated data. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion is not available in demo mode'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _resetAllSettings() {
    setState(() {
      _receiveNotifications = true;
      _soundEnabled = true;
      _vibrationEnabled = true;
      _autoAcceptEnabled = false;
      _offlineModeEnabled = false;
      _darkModeEnabled = true;
      _autoAcceptRadius = 2.0;
      _maxTripsPerDay = 20;
      _preferredLanguage = 'English';
      _distanceUnit = 'Kilometers';
    });
  }
}
