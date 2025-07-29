class Driver {
  final String id;
  final String name;
  final String phoneNumber;
  final String photo;
  final double rating;
  final int totalTrips;
  final String vehicleModel;
  final String vehicleColor;
  final String licensePlate;
  final DateTime joinDate;
  final Map<String, dynamic>? additionalInfo;

  Driver({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.photo,
    required this.rating,
    required this.totalTrips,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.licensePlate,
    required this.joinDate,
    this.additionalInfo,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      photo: json['photo'],
      rating: json['rating'].toDouble(),
      totalTrips: json['totalTrips'],
      vehicleModel: json['vehicleModel'],
      vehicleColor: json['vehicleColor'],
      licensePlate: json['licensePlate'],
      joinDate: DateTime.parse(json['joinDate']),
      additionalInfo: json['additionalInfo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'photo': photo,
      'rating': rating,
      'totalTrips': totalTrips,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'licensePlate': licensePlate,
      'joinDate': joinDate.toIso8601String(),
      'additionalInfo': additionalInfo,
    };
  }

  // Example method to get formatted join date
  String getFormattedJoinDate() {
    return "${joinDate.month}/${joinDate.year}";
  }

  // Calculate experience in months
  int get experienceMonths {
    final now = DateTime.now();
    return (now.year - joinDate.year) * 12 + now.month - joinDate.month;
  }
}

// Mock driver data for preview before real driver assignment
class DriverPreview {
  static Driver getNearbyDriver(String vehicleTypeId) {
    // This would typically come from a backend request, but for now we'll use mock data
    final drivers = [
      Driver(
        id: 'd001',
        name: 'Ahmed Al-Rashid',
        phoneNumber: '+964 751 234 5678',
        photo: 'assets/drivers/ahmed.jpg',
        rating: 4.9,
        totalTrips: 1243,
        vehicleModel: 'Toyota Camry 2023',
        vehicleColor: 'Black',
        licensePlate: 'BGW 5371',
        joinDate: DateTime(2022, 3, 15),
        additionalInfo: {
          'languages': ['Arabic', 'English'],
          'badges': ['Veteran Driver', 'Top Rated']
        },
      ),
      Driver(
        id: 'd002',
        name: 'Mohammed Karim',
        phoneNumber: '+964 771 987 6543',
        photo: 'assets/drivers/mohammed.jpg',
        rating: 4.7,
        totalTrips: 856,
        vehicleModel: 'Hyundai Sonata 2022',
        vehicleColor: 'White',
        licensePlate: 'BGW 3912',
        joinDate: DateTime(2022, 7, 10),
        additionalInfo: {
          'languages': ['Arabic', 'Kurdish'],
          'badges': ['Safe Driver']
        },
      ),
      Driver(
        id: 'd003',
        name: 'Zainab Hussein',
        phoneNumber: '+964 780 123 4567',
        photo: 'assets/drivers/zainab.jpg',
        rating: 4.8,
        totalTrips: 732,
        vehicleModel: 'Kia K5 2023',
        vehicleColor: 'Silver',
        licensePlate: 'BGW 8724',
        joinDate: DateTime(2022, 5, 22),
        additionalInfo: {
          'languages': ['Arabic', 'English', 'French'],
          'badges': ['Premium Driver', 'Excellent Service']
        },
      ),
      Driver(
        id: 'd004',
        name: 'Ali Mahmoud',
        phoneNumber: '+964 750 765 4321',
        photo: 'assets/drivers/ali.jpg',
        rating: 4.6,
        totalTrips: 934,
        vehicleModel: 'Chevrolet Malibu 2022',
        vehicleColor: 'Blue',
        licensePlate: 'BGW 2143',
        joinDate: DateTime(2022, 2, 8),
        additionalInfo: {
          'languages': ['Arabic', 'Turkish'],
          'badges': ['Veteran Driver']
        },
      ),
      Driver(
        id: 'd005',
        name: 'Fatima Al-Dulaimi',
        phoneNumber: '+964 771 345 6789',
        photo: 'assets/drivers/fatima.jpg',
        rating: 4.9,
        totalTrips: 672,
        vehicleModel: 'Toyota Avalon 2023',
        vehicleColor: 'Pearl White',
        licensePlate: 'BGW 9516',
        joinDate: DateTime(2022, 9, 12),
        additionalInfo: {
          'languages': ['Arabic', 'English'],
          'badges': ['Top Rated', 'Clean Car']
        },
      ),
    ];

    // For a real implementation, we'd filter by vehicle type and proximity
    // For now, just return a random driver from our list
    return drivers[DateTime.now().microsecond % drivers.length];
  }
}
