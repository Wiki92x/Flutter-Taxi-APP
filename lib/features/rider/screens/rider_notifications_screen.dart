// lib/features/rider/screens/rider_notifications_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../utils/app_logger_fixed.dart';
import '../../../utils/color_extensions.dart';
// Removed car_icon_provider.dart import since we only need color_extensions
import 'package:ahmed_taxi_clean/widgets/custom_app_bar.dart';
import '../services/notification_service.dart';

class RiderNotificationsScreen extends StatefulWidget {
  const RiderNotificationsScreen({super.key});

  @override
  State<RiderNotificationsScreen> createState() => _RiderNotificationsScreenState();
}

class _RiderNotificationsScreenState extends State<RiderNotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _notificationService.addListener(_loadNotifications);
  }

  @override
  void dispose() {
    _notificationService.removeListener(_loadNotifications);
    super.dispose();
  }

  void _loadNotifications() {
    if (mounted) {
      setState(() {
        _notifications = _notificationService.notifications;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: CustomAppBar(
        title: 'Notifications',
        actions: [
          if (_notifications.isNotEmpty)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              color: Colors.grey.shade800,
              onSelected: (value) {
                switch (value) {
                  case 'mark_all_read':
                    _notificationService.markAllAsRead();
                    break;
                  case 'clear_all':
                    _showClearAllDialog();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'mark_all_read',
                  child: Text('Mark all as read', style: TextStyle(color: Colors.white)),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Text('Clear all', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
        ],
      ),
      body: _notifications.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return _buildNotificationCard(notification);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Colors.white.withAlphaValue(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Notifications',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white.withAlphaValue(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll see important updates here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withAlphaValue(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: GestureDetector(
            onTap: () {
              if (!notification['isRead']) {
                _notificationService.markAsRead(notification['id']);
              }
              _handleNotificationTap(notification);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: notification['isRead'] 
                    ? Colors.white.withAlphaValue(0.05)
                    : Colors.white.withAlphaValue(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: notification['isRead'] 
                      ? Colors.white.withAlphaValue(0.2)
                      : Colors.white.withAlphaValue(0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon Container
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: notification['color'].withAlphaValue(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      notification['icon'],
                      color: notification['color'],
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notification['title'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: notification['isRead'] 
                                      ? FontWeight.w500 
                                      : FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (!notification['isRead'])
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade400,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 6),
                        
                        Text(
                          notification['message'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withAlphaValue(0.8),
                            height: 1.3,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Text(
                          notification['time'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withAlphaValue(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Actions menu
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: Colors.white.withAlphaValue(0.5),
                      size: 20,
                    ),
                    color: Colors.grey.shade800,
                    onSelected: (value) {
                      switch (value) {
                        case 'mark_read':
                          _notificationService.markAsRead(notification['id']);
                          break;
                        case 'remove':
                          _notificationService.removeNotification(notification['id']);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (!notification['isRead'])
                        const PopupMenuItem(
                          value: 'mark_read',
                          child: Text('Mark as read', style: TextStyle(color: Colors.white)),
                        ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Text('Remove', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleNotificationTap(Map<String, dynamic> notification) {
    // Handle different notification types
    switch (notification['type']) {
      case 'ride_completed':
        // Navigate to rating screen
        if (notification['data'] != null) {
          Navigator.pushNamed(
            context,
            '/ride-rating',
            arguments: notification['data'],
          );
        }
        break;
      case 'payment':
        // Navigate to payment history
        Navigator.pushNamed(context, '/payment-methods');
        break;
      case 'promotion':
        // Show promotion details
        _showPromotionDialog(notification);
        break;
      default:
        // Default action or no action
        break;
    }
  }

  void _showPromotionDialog(Map<String, dynamic> notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: Text(
          notification['title'],
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          notification['message'],
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Apply promotion or navigate to booking
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Use Now'),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Clear All Notifications', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to clear all notifications? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              _notificationService.clearAll();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}
