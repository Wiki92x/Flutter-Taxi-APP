// lib/features/rider/screens/payment_methods_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../utils/color_extensions.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String _selectedPaymentMethod = 'Cash';
  
  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'type': 'Cash',
      'icon': Icons.money,
      'description': 'Pay directly to driver',
      'isDefault': true,
      'isEnabled': true,
    },
    {
      'type': 'ZainCash',
      'icon': Icons.account_balance_wallet,
      'description': 'Mobile wallet (Zain Iraq)',
      'isDefault': false,
      'isEnabled': true,
      'balance': '25,000 IQD',
    },
    {
      'type': 'AsiaCell Cash',
      'icon': Icons.account_balance_wallet,
      'description': 'Mobile wallet (AsiaCell Iraq)',
      'isDefault': false,
      'isEnabled': true,
      'balance': '15,500 IQD',
    },
  ];

  final List<Map<String, dynamic>> _savedCards = [
    {
      'id': '1',
      'type': 'Visa',
      'lastFour': '4532',
      'expiryDate': '12/25',
      'isDefault': false,
      'cardHolder': 'Ahmed Ali',
    },
    {
      'id': '2',
      'type': 'Mastercard',
      'lastFour': '8901',
      'expiryDate': '08/26',
      'isDefault': false,
      'cardHolder': 'Ahmed Ali',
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
        title: const Text('Payment Methods', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _showAddPaymentMethodDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add Payment Method',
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
                // Quick Payment Methods
                _buildSectionHeader('Quick Payment'),
                const SizedBox(height: 12),
                ..._paymentMethods.map((method) => _buildPaymentMethodCard(method)),
                
                const SizedBox(height: 24),
                
                // Saved Cards
                _buildSectionHeader('Saved Cards'),
                const SizedBox(height: 12),
                if (_savedCards.isEmpty)
                  _buildEmptyCardsState()
                else
                  ..._savedCards.map((card) => _buildSavedCardCard(card)),
                
                const SizedBox(height: 16),
                _buildAddCardButton(),
                
                const SizedBox(height: 24),
                
                // Payment Settings
                _buildSectionHeader('Settings'),
                const SizedBox(height: 12),
                _buildPaymentSettingsCard(),
                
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

  Widget _buildPaymentMethodCard(Map<String, dynamic> method) {
    final isSelected = _selectedPaymentMethod == method['type'];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedPaymentMethod = method['type'];
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected 
                    ? Colors.blue.withAlphaValue(0.1)
                    : Colors.white.withAlphaValue(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected 
                      ? Colors.blue.withAlphaValue(0.5)
                      : Colors.white.withAlphaValue(0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getPaymentMethodColor(method['type']).withAlphaValue(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      method['icon'],
                      color: _getPaymentMethodColor(method['type']),
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              method['type'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            if (method['isDefault'])
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.withAlphaValue(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'DEFAULT',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          method['description'],
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        if (method['balance'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Balance: ${method['balance']}',
                            style: TextStyle(
                              color: Colors.green.shade400,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  if (isSelected)
                    Icon(
                      Icons.check_circle,
                      color: Colors.blue.shade400,
                      size: 24,
                    )
                  else
                    Icon(
                      Icons.radio_button_unchecked,
                      color: Colors.white.withAlphaValue(0.5),
                      size: 24,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedCardCard(Map<String, dynamic> card) {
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
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getCardColor(card['type']).withAlphaValue(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.credit_card,
                    color: _getCardColor(card['type']),
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            card['type'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '•••• ${card['lastFour']}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${card['cardHolder']} • Expires ${card['expiryDate']}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: Colors.white.withAlphaValue(0.7),
                  ),
                  color: Colors.grey.shade800,
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _editCard(card);
                        break;
                      case 'delete':
                        _deleteCard(card);
                        break;
                      case 'default':
                        _setDefaultCard(card);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Card', style: TextStyle(color: Colors.white)),
                    ),
                    const PopupMenuItem(
                      value: 'default',
                      child: Text('Set as Default', style: TextStyle(color: Colors.white)),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Remove Card', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCardsState() {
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
                Icons.credit_card_off,
                size: 48,
                color: Colors.white.withAlphaValue(0.5),
              ),
              const SizedBox(height: 12),
              const Text(
                'No saved cards',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a credit or debit card for faster payments',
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

  Widget _buildAddCardButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: GestureDetector(
          onTap: _showAddCardDialog,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withAlphaValue(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.withAlphaValue(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_card,
                  color: Colors.blue.shade400,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Add New Card',
                  style: TextStyle(
                    color: Colors.blue.shade400,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentSettingsCard() {
    return ClipRRect(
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
          child: Column(
            children: [
              _buildSettingTile(
                icon: Icons.receipt_long,
                title: 'Payment History',
                subtitle: 'View past transactions',
                onTap: () {
                  // Navigate to payment history
                },
              ),
              const Divider(color: Colors.white12),
              _buildSettingTile(
                icon: Icons.security,
                title: 'Payment Security',
                subtitle: 'Manage payment security settings',
                onTap: () {
                  // Navigate to security settings
                },
              ),
              const Divider(color: Colors.white12),
              _buildSettingTile(
                icon: Icons.help_outline,
                title: 'Payment Help',
                subtitle: 'Get help with payments',
                onTap: () {
                  // Navigate to payment help
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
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
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.white.withAlphaValue(0.7),
          fontSize: 12,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Colors.white.withAlphaValue(0.5),
      ),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Color _getPaymentMethodColor(String type) {
    switch (type.toLowerCase()) {
      case 'cash':
        return Colors.green;
      case 'zaincash':
        return Colors.purple;
      case 'asiacell cash':
        return Colors.blue;
      default:
        return Colors.white;
    }
  }

  Color _getCardColor(String type) {
    switch (type.toLowerCase()) {
      case 'visa':
        return Colors.blue;
      case 'mastercard':
        return Colors.orange;
      case 'amex':
        return Colors.green;
      default:
        return Colors.white;
    }
  }

  void _showAddPaymentMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Add Payment Method', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Choose a payment method to add to your account.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddCardDialog();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text('Add Card'),
          ),
        ],
      ),
    );
  }

  void _showAddCardDialog() {
    // TODO: Implement add card dialog with form
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add card functionality coming soon')),
    );
  }

  void _editCard(Map<String, dynamic> card) {
    // TODO: Implement edit card functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Edit ${card['type']} card')),
    );
  }

  void _deleteCard(Map<String, dynamic> card) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Remove Card', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to remove this ${card['type']} card ending in ${card['lastFour']}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _savedCards.removeWhere((c) => c['id'] == card['id']);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _setDefaultCard(Map<String, dynamic> card) {
    setState(() {
      for (var c in _savedCards) {
        c['isDefault'] = c['id'] == card['id'];
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${card['type']} card set as default')),
    );
  }
}