class VehicleType {
  final String id;
  final String name;
  final String description;
  final String icon;
  final double basePrice;
  final double pricePerKm;
  final int maxPassengers;
  final Map<String, bool> features; // Air conditioning, WiFi, etc.

  // Add iconPath getter
  String get iconPath => icon;
  
  // Add type getter - extracts the type from the id or icon path
  String get type {
    // First try to use the id as the type
    if (id.isNotEmpty) {
      return id.toLowerCase();
    }
    
    // Otherwise extract from icon path
    if (icon.contains('/')) {
      final filename = icon.split('/').last;
      if (filename.contains('_car')) {
        return filename.split('_car').first;
      }
      return filename.split('.').first;
    }
    
    // Default
    return 'comfort';
  }

  VehicleType({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.basePrice,
    required this.pricePerKm,
    required this.maxPassengers,
    required this.features,
  });

  factory VehicleType.fromJson(Map<String, dynamic> json) {
    return VehicleType(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      basePrice: json['basePrice'].toDouble(),
      pricePerKm: json['pricePerKm'].toDouble(),
      maxPassengers: json['maxPassengers'],
      features: Map<String, bool>.from(json['features']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'basePrice': basePrice,
      'pricePerKm': pricePerKm,
      'maxPassengers': maxPassengers,
      'features': features,
    };
  }
}

// Pre-defined vehicle types for the app
class VehicleTypes {
  static List<VehicleType> getAll() {
    return [
      VehicleType(
        id: 'economy',
        name: 'Economy',
        description: 'Affordable rides for everyday use',
        icon: 'assets/icons/economy_car.png',
        basePrice: 2000,  // In IQD
        pricePerKm: 500,  // In IQD
        maxPassengers: 4,
        features: {
          'airConditioning': true,
          'wifi': false,
          'childSeat': false,
          'accessibility': false,
        },
      ),
      VehicleType(
        id: 'comfort',
        name: 'Comfort',
        description: 'Spacious cars with extra comfort',
        icon: 'assets/icons/comfort_car.png',
        basePrice: 3000,  // In IQD
        pricePerKm: 700,  // In IQD
        maxPassengers: 4,
        features: {
          'airConditioning': true,
          'wifi': true,
          'childSeat': false,
          'accessibility': false,
        },
      ),
      VehicleType(
        id: 'premium',
        name: 'Premium',
        description: 'Luxury vehicles with top-rated drivers',
        icon: 'assets/icons/premium_car.png',
        basePrice: 5000,  // In IQD
        pricePerKm: 1000,  // In IQD
        maxPassengers: 4,
        features: {
          'airConditioning': true,
          'wifi': true,
          'childSeat': true,
          'accessibility': false,
        },
      ),
      VehicleType(
        id: 'family',
        name: 'Family',
        description: 'Larger vehicles for families and groups',
        icon: 'assets/icons/family_car.png',
        basePrice: 4000,  // In IQD
        pricePerKm: 800,  // In IQD
        maxPassengers: 6,
        features: {
          'airConditioning': true,
          'wifi': true,
          'childSeat': true,
          'accessibility': false,
        },
      ),
      VehicleType(
        id: 'accessible',
        name: 'Accessible',
        description: 'Wheelchair accessible vehicles',
        icon: 'assets/icons/accessible_car.png',
        basePrice: 3500,  // In IQD
        pricePerKm: 700,  // In IQD
        maxPassengers: 3,
        features: {
          'airConditioning': true,
          'wifi': false,
          'childSeat': false,
          'accessibility': true,
        },
      ),
    ];
  }

  static VehicleType getById(String id) {
    return getAll().firstWhere((vehicle) => vehicle.id == id, 
      orElse: () => getAll().first);
  }
}
