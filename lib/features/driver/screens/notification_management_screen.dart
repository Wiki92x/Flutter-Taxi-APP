import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";

class NotificationManagementScreen extends StatefulWidget {
  const NotificationManagementScreen({Key? key}) : super(key: key);

  @override
  State<NotificationManagementScreen> createState() => _NotificationManagementScreenState();
}

class _NotificationManagementScreenState extends State<NotificationManagementScreen> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'New Ride Request',
      message: 'You have a new ride request from Ahmed Mall to Airport',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      type: NotificationType.rideRequest,
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'Trip Completed',
      message: 'Your trip to City Center has been completed. Earnings: \$12.50',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      type: NotificationType.tripCompleted,
      isRead: true,
    ),
    NotificationItem(
      id: '3',
      title: 'Weekly Earnings Summary',
      message: 'You earned \$485.50 this week. Great job!',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.earnings,
      isRead: false,
    ),
    NotificationItem(
      id: '4',
      title: 'Document Expiry Alert',
      message: 'Your driving license expires in 30 days. Please renew it.',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      type: NotificationType.warning,
      isRead: true,
    ),
    NotificationItem(
      id: '5',
      title: 'System Update',
      message: 'App version 2.1.0 is available. Update for new features.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.system,
      isRead: false,
    ),
    NotificationItem(
      id: '6',
      title: 'Performance Milestone',
      message: 'Congratulations! You completed 100 trips this month.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      type: NotificationType.achievement,
      isRead: true,
    ),
  ];

  List<NotificationItem> _filteredNotifications = [];
  NotificationType? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _filteredNotifications = _notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Notifications',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_email_read, color: Colors.white70),
            onPressed: _markAllAsRead,
            tooltip: 'Mark all as read',
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.white70),
            onPressed: _clearAllNotifications,
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          _buildNotificationStats(),
          Expanded(
            child: _filteredNotifications.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredNotifications.length,
                    itemBuilder: (context, index) {
                      return _buildNotificationCard(_filteredNotifications[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip('All', null),
          _buildFilterChip('Ride Requests', NotificationType.rideRequest),
          _buildFilterChip('Earnings', NotificationType.earnings),
          _buildFilterChip('Warnings', NotificationType.warning),
          _buildFilterChip('System', NotificationType.system),
          _buildFilterChip('Achievements', NotificationType.achievement),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, NotificationType? type) {
    final isSelected = _selectedFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        backgroundColor: Colors.white.withAlphaValue(0.1),
        selectedColor: Colors.white,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? type : null;
            _filterNotifications();
          });
        },
      ),
    );
  }

  Widget _buildNotificationStats() {
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlphaValue(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlphaValue(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', _notifications.length.toString(), Icons.notifications),
          _buildStatItem('Unread', unreadCount.toString(), Icons.mark_email_unread),
          _buildStatItem('Today', _getTodayCount().toString(), Icons.today),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: notification.isRead 
            ? Colors.white.withAlphaValue(0.03)
            : Colors.white.withAlphaValue(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notification.isRead 
              ? Colors.white.withAlphaValue(0.1)
              : Colors.white.withAlphaValue(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlphaValue(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: _buildNotificationIcon(notification.type),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            if (!notification.isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              notification.message,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _formatTimestamp(notification.timestamp),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white70),
          color: const Color(0xFF2A2A2A),
          onSelected: (value) => _handleNotificationAction(notification, value),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'mark_read',
              child: Text(
                notification.isRead ? 'Mark as unread' : 'Mark as read',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
        onTap: () => _handleNotificationTap(notification),
      ),
    );
  }

  Widget _buildNotificationIcon(NotificationType type) {
    IconData icon;
    Color color;
    
    switch (type) {
      case NotificationType.rideRequest:
        icon = Icons.directions_car;
        color = Colors.blue;
        break;
      case NotificationType.tripCompleted:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case NotificationType.earnings:
        icon = Icons.account_balance_wallet;
        color = Colors.amber;
        break;
      case NotificationType.warning:
        icon = Icons.warning;
        color = Colors.orange;
        break;
      case NotificationType.system:
        icon = Icons.system_update;
        color = Colors.purple;
        break;
      case NotificationType.achievement:
        icon = Icons.emoji_events;
        color = Colors.yellow;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withAlphaValue(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off,
            size: 64,
            color: Colors.white.withAlphaValue(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: TextStyle(
              color: Colors.white.withAlphaValue(0.7),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up!',
            style: TextStyle(
              color: Colors.white.withAlphaValue(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _filterNotifications() {
    setState(() {
      if (_selectedFilter == null) {
        _filteredNotifications = _notifications;
      } else {
        _filteredNotifications = _notifications
            .where((notification) => notification.type == _selectedFilter)
            .toList();
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification.isRead = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _clearAllNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text(
          'Clear All Notifications',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will permanently delete all notifications. Continue?',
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
              setState(() {
                _notifications.clear();
                _filteredNotifications.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications cleared'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handleNotificationAction(NotificationItem notification, String action) {
    switch (action) {
      case 'mark_read':
        setState(() {
          notification.isRead = !notification.isRead;
        });
        break;
      case 'delete':
        setState(() {
          _notifications.remove(notification);
          _filteredNotifications.remove(notification);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification deleted'),
            backgroundColor: Colors.red,
          ),
        );
        break;
    }
  }

  void _handleNotificationTap(NotificationItem notification) {
    if (!notification.isRead) {
      setState(() {
        notification.isRead = true;
      });
    }

    // Handle navigation based on notification type
    switch (notification.type) {
      case NotificationType.rideRequest:
        // Navigate to dashboard or ride screen
        break;
      case NotificationType.earnings:
        Navigator.pushNamed(context, '/earnings');
        break;
      case NotificationType.warning:
        Navigator.pushNamed(context, '/document-management');
        break;
      case NotificationType.achievement:
        Navigator.pushNamed(context, '/performance-analytics');
        break;
      default:
        // Default action or show details
        break;
    }
  }

  int _getTodayCount() {
    final now = DateTime.now();
    return _notifications.where((notification) {
      return notification.timestamp.year == now.year &&
             notification.timestamp.month == now.month &&
             notification.timestamp.day == now.day;
    }).length;
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationType type;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });
}

enum NotificationType {
  rideRequest,
  tripCompleted,
  earnings,
  warning,
  system,
  achievement,
}
