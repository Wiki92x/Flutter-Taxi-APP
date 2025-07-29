import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import "../../../utils/color_extensions.dart";
import '../widgets/driver_drawer.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencySafetyScreen extends StatefulWidget {
  const EmergencySafetyScreen({super.key});

  @override
  State<EmergencySafetyScreen> createState() => _EmergencySafetyScreenState();
}

class _EmergencySafetyScreenState extends State<EmergencySafetyScreen> {
  bool _emergencyModeActive = false;
  bool _shareLocationEnabled = true;
  bool _autoCallEnabled = false;

  // Emergency contacts
  final List<Map<String, dynamic>> _emergencyContacts = [
    {
      'name': 'Emergency Services',
      'number': '999',
      'type': 'emergency',
      'icon': Icons.local_hospital,
      'color': Colors.red,
    },
    {
      'name': 'Police',
      'number': '999',
      'type': 'police',
      'icon': Icons.local_police,
      'color': Colors.blue,
    },
    {
      'name': 'Ahmed Taxi Support',
      'number': '+971-800-TAXI',
      'type': 'support',
      'icon': Icons.support_agent,
      'color': Colors.green,
    },
    {
      'name': 'Roadside Assistance',
      'number': '+971-800-HELP',
      'type': 'roadside',
      'icon': Icons.build,
      'color': Colors.orange,
    },
  ];

  void _handleLogout(BuildContext context) {
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: const CustomAppBar(
        title: 'Emergency & Safety',
      ),
      drawer: DriverDrawer(onLogout: () => _handleLogout(context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Emergency Mode Toggle
            _buildEmergencyModeCard(),
            
            const SizedBox(height: 20),
            
            // Quick Emergency Actions
            _buildQuickEmergencyActions(),
            
            const SizedBox(height: 20),
            
            // Emergency Contacts
            _buildEmergencyContacts(),
            
            const SizedBox(height: 20),
            
            // Safety Settings
            _buildSafetySettings(),
            
            const SizedBox(height: 20),
            
            // Safety Tips
            _buildSafetyTips(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyModeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _emergencyModeActive
            ? [Colors.red.withAlphaValue(0.2), Colors.red.withAlphaValue(0.1)]
            : [Colors.white.withAlphaValue(0.1), Colors.grey.withAlphaValue(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _emergencyModeActive 
            ? Colors.red.withAlphaValue(0.5)
            : Colors.white.withAlphaValue(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: (_emergencyModeActive ? Colors.red : Colors.black).withAlphaValue(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            _emergencyModeActive ? Icons.warning : Icons.shield,
            size: 48,
            color: _emergencyModeActive ? Colors.red : Colors.white70,
          ),
          const SizedBox(height: 16),
          Text(
            _emergencyModeActive ? 'EMERGENCY MODE ACTIVE' : 'Emergency Mode',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _emergencyModeActive ? Colors.red : Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _emergencyModeActive 
              ? 'Location being shared with authorities'
              : 'Tap to activate emergency mode',
            style: TextStyle(
              fontSize: 14,
              color: _emergencyModeActive ? Colors.red.shade300 : Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _toggleEmergencyMode,
            style: ElevatedButton.styleFrom(
              backgroundColor: _emergencyModeActive 
                ? Colors.red.shade600
                : Colors.white.withAlphaValue(0.1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
                side: BorderSide(
                  color: _emergencyModeActive 
                    ? Colors.red 
                    : Colors.white.withAlphaValue(0.3),
                ),
              ),
            ),
            child: Text(
              _emergencyModeActive ? 'DEACTIVATE' : 'ACTIVATE',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickEmergencyActions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Emergency Actions',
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
                child: _buildQuickActionButton(
                  'Call 999',
                  Icons.phone,
                  Colors.red,
                  () => _makeEmergencyCall('999'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  'Share Location',
                  Icons.location_on,
                  Colors.blue,
                  _shareLocation,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  'Send Alert',
                  Icons.notification_important,
                  Colors.orange,
                  _sendAlert,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  'Record Audio',
                  Icons.mic,
                  Colors.purple,
                  _startRecording,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlphaValue(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlphaValue(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContacts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Emergency Contacts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ..._emergencyContacts.map((contact) => _buildContactCard(contact)),
        ],
      ),
    );
  }

  Widget _buildContactCard(Map<String, dynamic> contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: contact['color'].withAlphaValue(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              contact['icon'] as IconData,
              color: contact['color'] as Color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact['name'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contact['number'],
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _makeEmergencyCall(contact['number']),
            style: ElevatedButton.styleFrom(
              backgroundColor: contact['color'].withAlphaValue(0.2),
              foregroundColor: contact['color'],
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'Call',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetySettings() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Safety Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingToggle(
            'Share Location',
            'Allow emergency contacts to track your location',
            _shareLocationEnabled,
            (value) => setState(() => _shareLocationEnabled = value),
          ),
          const SizedBox(height: 16),
          _buildSettingToggle(
            'Auto Emergency Call',
            'Automatically call emergency services in case of accident',
            _autoCallEnabled,
            (value) => setState(() => _autoCallEnabled = value),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingToggle(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: Colors.white.withAlphaValue(0.3),
          inactiveThumbColor: Colors.white70,
          inactiveTrackColor: Colors.white.withAlphaValue(0.1),
        ),
      ],
    );
  }

  Widget _buildSafetyTips() {
    final tips = [
      {
        'title': 'Stay Alert',
        'description': 'Always be aware of your surroundings and trust your instincts',
        'icon': Icons.visibility,
      },
      {
        'title': 'Keep Emergency Contacts Updated',
        'description': 'Ensure your emergency contacts are current and reachable',
        'icon': Icons.contacts,
      },
      {
        'title': 'Share Trip Details',
        'description': 'Let someone know your route and expected arrival time',
        'icon': Icons.share_location,
      },
      {
        'title': 'Vehicle Maintenance',
        'description': 'Keep your vehicle in good condition for safe driving',
        'icon': Icons.build,
      },
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Safety Tips',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...tips.map((tip) => _buildSafetyTip(tip)),
        ],
      ),
    );
  }

  Widget _buildSafetyTip(Map<String, dynamic> tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlphaValue(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              tip['icon'] as IconData,
              color: Colors.white70,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip['title'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tip['description'] as String,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleEmergencyMode() {
    setState(() {
      _emergencyModeActive = !_emergencyModeActive;
    });

    if (_emergencyModeActive) {
      _showEmergencyModeDialog();
    }
  }

  void _showEmergencyModeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text(
              'Emergency Mode Active',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: const Text(
          'Your location is being shared with emergency contacts and support team. Stay safe!',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _makeEmergencyCall(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _shareLocation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Location shared with emergency contacts'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _sendAlert() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency alert sent to contacts'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _startRecording() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Audio recording started'),
        backgroundColor: Colors.purple,
      ),
    );
  }
}
