// lib/features/rider/services/notification_service.dart
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final List<Map<String, dynamic>> _notifications = [];
  final List<VoidCallback> _listeners = [];
  int _unreadCount = 0;

  // Getters
  List<Map<String, dynamic>> get notifications => List.from(_notifications);
  int get unreadCount => _unreadCount;

  // Add listener for notification updates
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  // Remove listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  // Add a new notification
  void addNotification({
    required String title,
    required String message,
    required String type,
    IconData? icon,
    Color? color,
    Map<String, dynamic>? data,
  }) {
    final notification = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'message': message,
      'type': type,
      'time': _formatTime(DateTime.now()),
      'timestamp': DateTime.now(),
      'isRead': false,
      'icon': icon ?? _getDefaultIcon(type),
      'color': color ?? _getDefaultColor(type),
      'data': data,
    };

    _notifications.insert(0, notification);
    _unreadCount++;
    _notifyListeners();
  }

  // Mark notification as read
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1 && !_notifications[index]['isRead']) {
      _notifications[index]['isRead'] = true;
      _unreadCount--;
      _notifyListeners();
    }
  }

  // Mark all notifications as read
  void markAllAsRead() {
    for (var notification in _notifications) {
      notification['isRead'] = true;
    }
    _unreadCount = 0;
    _notifyListeners();
  }

  // Remove notification
  void removeNotification(String notificationId) {
    final index = _notifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1) {
      if (!_notifications[index]['isRead']) {
        _unreadCount--;
      }
      _notifications.removeAt(index);
      _notifyListeners();
    }
  }

  // Clear all notifications
  void clearAll() {
    _notifications.clear();
    _unreadCount = 0;
    _notifyListeners();
  }

  // Ride-specific notification methods
  void notifyRideAccepted({
    required String driverName,
    required String eta,
    Map<String, dynamic>? rideData,
  }) {
    addNotification(
      title: 'Ride Accepted!',
      message: '$driverName accepted your ride request. ETA: $eta',
      type: 'ride_accepted',
      icon: Icons.check_circle,
      color: Colors.green,
      data: rideData,
    );
  }

  void notifyDriverArrived({
    required String driverName,
    required String location,
    Map<String, dynamic>? rideData,
  }) {
    addNotification(
      title: 'Driver Arrived',
      message: '$driverName is waiting for you at $location',
      type: 'driver_arrived',
      icon: Icons.directions_car,
      color: Colors.blue,
      data: rideData,
    );
  }

  void notifyRideStarted({
    required String destination,
    Map<String, dynamic>? rideData,
  }) {
    addNotification(
      title: 'Ride Started',
      message: 'Your journey to $destination has begun',
      type: 'ride_started',
      icon: Icons.play_arrow,
      color: Colors.blue,
      data: rideData,
    );
  }

  void notifyRideCompleted({
    required String fare,
    Map<String, dynamic>? rideData,
  }) {
    addNotification(
      title: 'Ride Completed',
      message: 'Your ride is complete. Fare: $fare. Please rate your driver!',
      type: 'ride_completed',
      icon: Icons.flag,
      color: Colors.green,
      data: rideData,
    );
  }

  void notifyPaymentProcessed({
    required String amount,
    required String method,
    Map<String, dynamic>? paymentData,
  }) {
    addNotification(
      title: 'Payment Successful',
      message: 'Payment of $amount processed via $method',
      type: 'payment',
      icon: Icons.payment,
      color: Colors.green,
      data: paymentData,
    );
  }

  void notifyPromotion({
    required String title,
    required String description,
    Map<String, dynamic>? promoData,
  }) {
    addNotification(
      title: title,
      message: description,
      type: 'promotion',
      icon: Icons.local_offer,
      color: Colors.orange,
      data: promoData,
    );
  }

  void notifyEmergency({
    required String message,
    Map<String, dynamic>? emergencyData,
  }) {
    addNotification(
      title: 'Emergency Alert',
      message: message,
      type: 'emergency',
      icon: Icons.warning,
      color: Colors.red,
      data: emergencyData,
    );
  }

  // Helper methods
  IconData _getDefaultIcon(String type) {
    switch (type) {
      case 'ride_accepted':
      case 'ride_completed':
        return Icons.check_circle;
      case 'driver_arrived':
        return Icons.directions_car;
      case 'ride_started':
        return Icons.play_arrow;
      case 'payment':
        return Icons.payment;
      case 'promotion':
        return Icons.local_offer;
      case 'emergency':
        return Icons.warning;
      case 'system':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  Color _getDefaultColor(String type) {
    switch (type) {
      case 'ride_accepted':
      case 'ride_completed':
      case 'payment':
        return Colors.green;
      case 'driver_arrived':
      case 'ride_started':
        return Colors.blue;
      case 'promotion':
        return Colors.orange;
      case 'emergency':
        return Colors.red;
      case 'system':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  // Initialize with some sample notifications for demo
  void initializeSampleNotifications() {
    if (_notifications.isEmpty) {
      // Add some sample notifications
      addNotification(
        title: 'Welcome to Ahmed Taxi!',
        message: 'Thank you for choosing our service. Enjoy safe rides!',
        type: 'system',
      );

      Future.delayed(const Duration(seconds: 1), () {
        addNotification(
          title: 'Promotion Available',
          message: 'Get 20% off your next 3 rides! Use code SAVE20.',
          type: 'promotion',
        );
      });
    }
  }
}
