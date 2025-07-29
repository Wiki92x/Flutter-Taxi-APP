class PromoCode {
  final String code;
  final String description;
  final double discountAmount; // Fixed amount in IQD
  final double discountPercentage; // Percentage discount (0-100)
  final bool isPercentage; // Whether this is a percentage discount
  final DateTime validFrom;
  final DateTime validUntil;
  final double? minimumFare; // Minimum fare required to apply this code
  final double? maximumDiscount; // Maximum discount amount for percentage discounts
  final int? usageLimit; // Maximum number of times this code can be used
  final bool isActive;

  PromoCode({
    required this.code,
    required this.description,
    double discountAmount = 0,
    double discountPercentage = 0,
    required this.isPercentage,
    required this.validFrom,
    required this.validUntil,
    this.minimumFare,
    this.maximumDiscount,
    this.usageLimit,
    this.isActive = true,
    double? discount,  // Add the discount parameter
  }) : this.discountAmount = discount != null && !isPercentage ? discount : discountAmount,
       this.discountPercentage = discount != null && isPercentage ? discount : discountPercentage;

  factory PromoCode.fromJson(Map<String, dynamic> json) {
    return PromoCode(
      code: json['code'],
      description: json['description'],
      discountAmount: json['discountAmount'] ?? 0,
      discountPercentage: json['discountPercentage'] ?? 0,
      isPercentage: json['isPercentage'],
      validFrom: DateTime.parse(json['validFrom']),
      validUntil: DateTime.parse(json['validUntil']),
      minimumFare: json['minimumFare'],
      maximumDiscount: json['maximumDiscount'],
      usageLimit: json['usageLimit'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'description': description,
      'discountAmount': discountAmount,
      'discountPercentage': discountPercentage,
      'isPercentage': isPercentage,
      'validFrom': validFrom.toIso8601String(),
      'validUntil': validUntil.toIso8601String(),
      'minimumFare': minimumFare,
      'maximumDiscount': maximumDiscount,
      'usageLimit': usageLimit,
      'isActive': isActive,
    };
  }

  // Check if promo code is valid now
  bool isValid() {
    final now = DateTime.now();
    return isActive && now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  // Calculate discount amount for a given fare
  double calculateDiscount(double fare) {
    // Check minimum fare requirement if applicable
    if (minimumFare != null && fare < minimumFare!) {
      return 0;
    }

    double discount;
    if (isPercentage) {
      discount = fare * (discountPercentage / 100);
      
      // Cap discount at maximum if specified
      if (maximumDiscount != null && discount > maximumDiscount!) {
        discount = maximumDiscount!;
      }
    } else {
      discount = discountAmount;
    }

    // Ensure discount doesn't exceed fare amount
    return discount > fare ? fare : discount;
  }
}

// Example promo codes
class PromoCodes {
  static List<PromoCode> getAvailable() {
    final now = DateTime.now();
    
    return [
      PromoCode(
        code: 'WELCOME25',
        description: '25% off your first ride (up to 5,000 IQD)',
        discountAmount: 0,
        discountPercentage: 25,
        isPercentage: true,
        validFrom: now.subtract(const Duration(days: 30)),
        validUntil: now.add(const Duration(days: 60)),
        maximumDiscount: 5000,
      ),
      PromoCode(
        code: 'SUMMER2025',
        description: '2,000 IQD off your next ride',
        discountAmount: 2000,
        discountPercentage: 0,
        isPercentage: false,
        validFrom: DateTime(2025, 6, 1),
        validUntil: DateTime(2025, 8, 31),
        minimumFare: 5000,
      ),
      PromoCode(
        code: 'WEEKEND15',
        description: '15% off weekend rides',
        discountAmount: 0,
        discountPercentage: 15,
        isPercentage: true,
        validFrom: now.subtract(const Duration(days: 10)),
        validUntil: now.add(const Duration(days: 90)),
        maximumDiscount: 3000,
        minimumFare: 4000,
      ),
    ];
  }

  // Validate a specific promo code
  static PromoCode? validate(String code) {
    final normalizedCode = code.toUpperCase().trim();
    final availableCodes = getAvailable();
    
    try {
      final promoCode = availableCodes.firstWhere(
        (promo) => promo.code == normalizedCode && promo.isValid()
      );
      return promoCode;
    } catch (e) {
      return null;
    }
  }
}
