// lib/features/rider/screens/referral_system_screen.dart
import 'dart:ui';
import "../../../utils/color_extensions.dart";
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReferralSystemScreen extends StatefulWidget {
  const ReferralSystemScreen({super.key});

  @override
  State<ReferralSystemScreen> createState() => _ReferralSystemScreenState();
}

class _ReferralSystemScreenState extends State<ReferralSystemScreen> {
  static const Color _goldColor = Color(0xFFFFD700);
  
  final String _referralCode = 'AHMED2025';
  int _totalReferrals = 12;
  int _pendingRewards = 3;
  int _earnedPoints = 1200;
  
  // Updated referral history with current date (July 22, 2025)
  final List<Map<String, dynamic>> _referralHistory = [
    {
      'name': 'Sarah Al-Zahra',
      'status': 'Completed',
      'date': '2025-07-18', // 4 days ago
      'reward': 100,
      'rides': 5,
    },
    {
      'name': 'Omar Hassan',
      'status': 'Active',
      'date': '2025-07-15', // 7 days ago
      'reward': 100,
      'rides': 3,
    },
    {
      'name': 'Fatima Ahmed',
      'status': 'Pending',
      'date': '2025-07-22', // Today
      'reward': 0,
      'rides': 1,
    },
  ];

  final List<Map<String, dynamic>> _referralTiers = [
    {
      'tier': 'Bronze Referrer',
      'requirement': '1-5 referrals',
      'bonus': '100 points per referral',
      'current': true,
    },
    {
      'tier': 'Silver Referrer',
      'requirement': '6-15 referrals',
      'bonus': '150 points per referral',
      'current': false,
    },
    {
      'tier': 'Gold Referrer',
      'requirement': '16+ referrals',
      'bonus': '200 points per referral',
      'current': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.black.withAlphaValue(0.3),
        elevation: 0,
        title: const Text('Refer & Earn', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _showReferralGuide,
            icon: const Icon(Icons.help_outline),
            tooltip: 'How it Works',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F0F), Color(0xFF1C1C1C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Referral Stats Summary
                _buildReferralStatsCard(),
                
                const SizedBox(height: 24),
                
                // Referral Code Share
                _buildReferralCodeCard(),
                
                const SizedBox(height: 24),
                
                // Referral Progress
                _buildReferralProgressCard(),
                
                const SizedBox(height: 24),
                
                // Share Options
                _buildSectionHeader('Share Your Code'),
                const SizedBox(height: 12),
                _buildShareOptionsGrid(),
                
                const SizedBox(height: 24),
                
                // Referral History
                _buildSectionHeader('Referral History'),
                const SizedBox(height: 12),
                if (_referralHistory.isEmpty)
                  _buildEmptyReferrals()
                else
                  ..._referralHistory.map((referral) => _buildReferralHistoryCard(referral)),
                
                const SizedBox(height: 24),
                
                // Referral Tiers
                _buildSectionHeader('Referral Tiers'),
                const SizedBox(height: 12),
                _buildReferralTiers(),
                
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildReferralStatsCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green.withAlphaValue(0.2),
                Colors.teal.withAlphaValue(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.green.withAlphaValue(0.3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.green.withAlphaValue(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.people,
                      color: Colors.green,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Referrals',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '$_totalReferrals',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlphaValue(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Bronze Referrer',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: _buildReferralStat('Pending', '$_pendingRewards', Icons.hourglass_empty, Colors.orange),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withAlphaValue(0.2),
                  ),
                  Expanded(
                    child: _buildReferralStat('Earned Points', '$_earnedPoints', Icons.stars, _goldColor),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.white.withAlphaValue(0.2),
                  ),
                  Expanded(
                    child: _buildReferralStat('This Month', '4', Icons.calendar_month, Colors.blue),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferralStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildReferralCodeCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.card_giftcard, color: Colors.blue.shade400, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'Your Referral Code',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlphaValue(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withAlphaValue(0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _referralCode,
                        style: TextStyle(
                          color: Colors.blue.shade400,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: _copyReferralCode,
                      icon: Icon(Icons.copy, color: Colors.blue.shade400),
                      tooltip: 'Copy Code',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 12),
              
              Text(
                'Share this code with friends. They get 50 points, you get 100 points when they complete their first ride!',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferralProgressCard() {
    // Calculate progress to next tier (each tier is 5 referrals)
    // Example: If user has 12 referrals, they're at 2/5 progress to next tier (tier breakpoints are at 5, 10, 15, etc.)
    final progressToNext = (_totalReferrals % 5) / 5.0;
    
    // Calculate how many referrals needed to reach next tier
    // For 12 referrals, next tier is at 15 (3rd tier)
    final nextTierAt = ((_totalReferrals ~/ 5) + 1) * 5;
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.green.shade400, size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'Progress to Next Tier',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  const Text(
                    'Bronze',
                    style: TextStyle(
                      color: Colors.brown,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlphaValue(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progressToNext.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.brown, Colors.grey.shade400],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Text(
                    'Silver',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Text(
                '${nextTierAt - _totalReferrals} more referrals to reach Silver tier',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareOptionsGrid() {
    final shareOptions = [
      {'name': 'WhatsApp', 'icon': Icons.message, 'color': Colors.green},
      {'name': 'SMS', 'icon': Icons.sms, 'color': Colors.blue},
      {'name': 'Email', 'icon': Icons.email, 'color': Colors.red},
      {'name': 'Copy Link', 'icon': Icons.link, 'color': Colors.purple},
      {'name': 'Facebook', 'icon': Icons.facebook, 'color': Colors.indigo},
      {'name': 'More', 'icon': Icons.more_horiz, 'color': Colors.grey},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: shareOptions.length,
      itemBuilder: (context, index) {
        final option = shareOptions[index];
        return _buildShareOptionCard(option);
      },
    );
  }

  Widget _buildShareOptionCard(Map<String, dynamic> option) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: GestureDetector(
          onTap: () => _shareVia(option['name']),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withAlphaValue(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withAlphaValue(0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: option['color'].withAlphaValue(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    option['icon'],
                    color: option['color'],
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  option['name'],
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
      ),
    );
  }

  Widget _buildReferralHistoryCard(Map<String, dynamic> referral) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withAlphaValue(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withAlphaValue(0.2)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _getStatusColor(referral['status']).withAlphaValue(0.2),
                  child: Text(
                    referral['name'].split(' ').map((n) => n[0]).join(),
                    style: TextStyle(
                      color: _getStatusColor(referral['status']),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        referral['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getStatusColor(referral['status']).withAlphaValue(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              referral['status'],
                              style: TextStyle(
                                color: _getStatusColor(referral['status']),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${referral['rides']} rides',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Joined: ${referral['date']}',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (referral['reward'] > 0) ...[
                      Row(
                        children: [
                          Icon(Icons.stars, color: _goldColor, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${referral['reward']}',
                            style: TextStyle(
                              color: _goldColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      Text(
                        'Pending',
                        style: TextStyle(
                          color: Colors.orange.shade400,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyReferrals() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withAlphaValue(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withAlphaValue(0.2)),
          ),
          child: Column(
            children: [
              Icon(
                Icons.people_outline,
                size: 48,
                color: Colors.white.withAlphaValue(0.5),
              ),
              const SizedBox(height: 12),
              const Text(
                'No referrals yet',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Share your code to start earning rewards',
                style: TextStyle(
                  color: Colors.white.withAlphaValue(0.7),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferralTiers() {
    return Column(
      children: _referralTiers.map((tier) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tier['current'] 
                    ? Colors.green.withAlphaValue(0.1)
                    : Colors.white.withAlphaValue(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: tier['current'] 
                      ? Colors.green.withAlphaValue(0.3)
                      : Colors.white.withAlphaValue(0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tier['current'] 
                          ? Colors.green.withAlphaValue(0.2)
                          : Colors.white.withAlphaValue(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      tier['current'] ? Icons.verified : Icons.lock,
                      color: tier['current'] ? Colors.green : Colors.white.withAlphaValue(0.5),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tier['tier'],
                          style: TextStyle(
                            color: tier['current'] ? Colors.white : Colors.white.withAlphaValue(0.7),
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tier['requirement'],
                          style: TextStyle(
                            color: tier['current'] ? Colors.white70 : Colors.white.withAlphaValue(0.5),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    tier['bonus'],
                    style: TextStyle(
                      color: tier['current'] ? Colors.green : Colors.white.withAlphaValue(0.5),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )).toList(),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'active':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.white;
    }
  }

  void _copyReferralCode() {
    Clipboard.setData(ClipboardData(text: _referralCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Referral code copied to clipboard!')),
    );
  }

  void _shareVia(String platform) {
    final message = 'Hey! Join Ahmed Taxi using my referral code "$_referralCode" and get 50 points on your first ride! Download the app now.';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sharing via $platform: $message')),
    );
  }

  void _showReferralGuide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('How Referrals Work', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGuideStep('1', 'Share your unique referral code', Icons.share),
              _buildGuideStep('2', 'Friend downloads and signs up', Icons.download),
              _buildGuideStep('3', 'Friend completes first ride', Icons.directions_car),
              _buildGuideStep('4', 'You both earn reward points!', Icons.celebration),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideStep(String step, String description, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.green.withAlphaValue(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(icon, color: Colors.white70, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
