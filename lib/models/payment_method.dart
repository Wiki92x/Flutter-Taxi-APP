class PaymentMethod {
  final String id;
  final String name;
  final String icon;
  final bool isEnabled;
  final String description;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.icon,
    this.isEnabled = true,
    required this.description,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      isEnabled: json['isEnabled'] ?? true,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'isEnabled': isEnabled,
      'description': description,
    };
  }
}

// Pre-defined payment methods for the app
class PaymentMethods {
  static List<PaymentMethod> getAll() {
    return [
      PaymentMethod(
        id: 'cash',
        name: 'Cash on Delivery',
        icon: 'assets/icons/cash_payment.png',
        description: 'Pay with cash directly to the driver',
      ),
      PaymentMethod(
        id: 'zain_cash',
        name: 'Zain Cash',
        icon: 'assets/icons/zain_cash.png',
        description: 'Pay using your Zain Cash mobile wallet',
      ),
      PaymentMethod(
        id: 'credit_card',
        name: 'Credit Card',
        icon: 'assets/icons/credit_card.png',
        description: 'Pay with Visa, Mastercard, or American Express',
      ),
      PaymentMethod(
        id: 'asia_hawala',
        name: 'Asia Hawala',
        icon: 'assets/icons/asia_hawala.png',
        description: 'Pay using your Asia Hawala account',
      ),
      PaymentMethod(
        id: 'digital_wallet',
        name: 'App Wallet',
        icon: 'assets/icons/digital_wallet.png',
        description: 'Pay using your app wallet balance',
      ),
    ];
  }

  static PaymentMethod getById(String id) {
    return getAll().firstWhere((payment) => payment.id == id, 
      orElse: () => getAll().first);
  }
}
