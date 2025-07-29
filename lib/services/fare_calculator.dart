import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/driver.dart';
import '../models/payment_method.dart';
import '../models/promo_code.dart';
import '../models/ride_route.dart';
import '../models/vehicle_type.dart';
import '../features/rider/widgets/animated_car_marker.dart';

class FareCalculator {
  // Base fare for a ride (IQD)
  static const double DEFAULT_BASE_FARE = 2000;
  
  // Rate per kilometer (IQD)
  static const double DEFAULT_RATE_PER_KM = 500;
  
  // Rate per minute (IQD)
  static const double RATE_PER_MINUTE = 50;
  
  // Surge multiplier factors
  static const double PEAK_HOUR_MULTIPLIER = 1.2;
  static const double HIGH_DEMAND_MULTIPLIER = 1.5;
  static const double BAD_WEATHER_MULTIPLIER = 1.3;
  
  // Default booking fee
  static const double BOOKING_FEE = 500;
  
  // Additional stop fee
  static const double ADDITIONAL_STOP_FEE = 1000;
  
  // Calculate the total fare for a ride
  static Map<String, dynamic> calculateFare({
    required RideRoute route,
    required VehicleType vehicleType,
    PromoCode? promoCode,
    bool isPeakHour = false,
    bool isHighDemand = false,
    bool isBadWeather = false,
  }) {
    // Base calculation
    final baseFare = vehicleType.basePrice;
    final distanceCharge = route.distanceInKm * vehicleType.pricePerKm;
    final timeCharge = route.estimatedDuration.inMinutes * RATE_PER_MINUTE;
    
    // Additional stops charge
    final additionalStopsCharge = route.intermediateStops.length * ADDITIONAL_STOP_FEE;
    
    // Apply surge pricing if applicable
    double surgeFactor = 1.0;
    final surgeReasons = <String>[];
    
    if (isPeakHour) {
      surgeFactor *= PEAK_HOUR_MULTIPLIER;
      surgeReasons.add('Peak Hour');
    }
    
    if (isHighDemand) {
      surgeFactor *= HIGH_DEMAND_MULTIPLIER;
      surgeReasons.add('High Demand');
    }
    
    if (isBadWeather) {
      surgeFactor *= BAD_WEATHER_MULTIPLIER;
      surgeReasons.add('Bad Weather');
    }
    
    // Calculate subtotal before any discounts
    final subtotal = (baseFare + distanceCharge + timeCharge + additionalStopsCharge) * surgeFactor;
    final bookingFee = BOOKING_FEE;
    double total = subtotal + bookingFee;
    
    // Apply promo code if valid
    double discountAmount = 0;
    if (promoCode != null && promoCode.isValid()) {
      discountAmount = promoCode.calculateDiscount(total);
      total -= discountAmount;
    }
    
    // Round to nearest 500 IQD (common practice in Iraq)
    total = (total / 500).ceil() * 500;
    
    return {
      'baseFare': baseFare,
      'distanceCharge': distanceCharge,
      'timeCharge': timeCharge,
      'additionalStopsCharge': additionalStopsCharge,
      'surgeFactor': surgeFactor,
      'surgeReasons': surgeReasons,
      'subtotal': subtotal,
      'bookingFee': bookingFee,
      'discountAmount': discountAmount,
      'total': total,
      'currency': 'IQD',
    };
  }
  
  // Get dynamic surge status based on time of day, location, etc.
  static Map<String, bool> getSurgeStatus() {
    final now = DateTime.now();
    final hour = now.hour;
    
    // Example logic for peak hours (7-9 AM and 5-7 PM)
    final isPeakHour = (hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19);
    
    // This would come from backend in real implementation
    // For demo, we'll set high demand randomly
    final isHighDemand = now.millisecond % 3 == 0;
    
    // Weather condition would come from a weather API
    // For demo, we'll set bad weather randomly
    final isBadWeather = now.millisecond % 7 == 0;
    
    return {
      'isPeakHour': isPeakHour,
      'isHighDemand': isHighDemand,
      'isBadWeather': isBadWeather,
    };
  }
}
