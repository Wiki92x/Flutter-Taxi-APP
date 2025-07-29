// lib/features/rider/services/ride_integration_service.dart
import 'notification_service.dart';

class RideIntegrationService {
  static final RideIntegrationService _instance = RideIntegrationService._internal();
  factory RideIntegrationService() => _instance;
  RideIntegrationService._internal();

  final NotificationService _notificationService = NotificationService();

  // Simulate ride lifecycle with notifications
  Future<void> simulateRideFlow() async {
    // 1. Ride request sent
    print('🚗 Ride request sent...');
    
    // 2. Ride accepted (after 3 seconds)
    await Future.delayed(const Duration(seconds: 3));
    _notificationService.notifyRideAccepted(
      driverName: 'Ahmed Al-Rashid',
      eta: '5 minutes',
      rideData: {
        'id': 'ride_${DateTime.now().millisecondsSinceEpoch}',
        'driverName': 'Ahmed Al-Rashid',
        'driverRating': 4.8,
        'vehicleModel': 'Toyota Prius',
        'plateNumber': 'AB1234',
        'pickup': 'Al-Mansour District, Baghdad',
        'dropoff': 'Zayouna District, Baghdad',
        'fare': '8,500 IQD',
        'distance': '12.5 km',
        'duration': '18 min',
      },
    );
    
    // 3. Driver arrived (after 5 minutes)
    await Future.delayed(const Duration(seconds: 2));
    _notificationService.notifyDriverArrived(
      driverName: 'Ahmed Al-Rashid',
      location: 'Al-Mansour District',
      rideData: {
        'driverPhone': '+964 770 123 4567',
      },
    );
    
    // 4. Ride started (after 1 minute)
    await Future.delayed(const Duration(seconds: 2));
    _notificationService.notifyRideStarted(
      destination: 'Zayouna District, Baghdad',
    );
    
    // 5. Ride completed (after 18 minutes)
    await Future.delayed(const Duration(seconds: 3));
    _notificationService.notifyRideCompleted(
      fare: '8,500 IQD',
      rideData: {
        'id': 'ride_${DateTime.now().millisecondsSinceEpoch}',
        'driverName': 'Ahmed Al-Rashid',
        'driverRating': 4.8,
        'vehicleModel': 'Toyota Prius',
        'plateNumber': 'AB1234',
        'pickup': 'Al-Mansour District, Baghdad',
        'dropoff': 'Zayouna District, Baghdad',
        'fare': '8,500 IQD',
        'distance': '12.5 km',
        'duration': '18 min',
      },
    );
    
    // 6. Payment processed (after 1 minute)
    await Future.delayed(const Duration(seconds: 1));
    _notificationService.notifyPaymentProcessed(
      amount: '8,500 IQD',
      method: 'ZainCash',
    );
  }

  // Trigger promotional notifications
  void sendPromotionalNotifications() {
    _notificationService.notifyPromotion(
      title: 'Weekend Special!',
      description: 'Get 25% off on all rides this weekend. Use code WEEKEND25',
      promoData: {
        'code': 'WEEKEND25',
        'discount': 25,
        'validUntil': '2025-07-23',
      },
    );
  }

  // Emergency notification
  void triggerEmergencyAlert() {
    _notificationService.notifyEmergency(
      message: 'Emergency contacts have been notified of your current location',
      emergencyData: {
        'location': 'Al-Mansour District, Baghdad',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  // Payment notifications
  void notifyPaymentSuccess(String amount, String method) {
    _notificationService.notifyPaymentProcessed(
      amount: amount,
      method: method,
    );
  }

  // Utility to get notification service
  NotificationService get notificationService => _notificationService;
}
