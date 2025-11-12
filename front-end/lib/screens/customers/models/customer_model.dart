class Customer {
  final String? id;
  final String name;
  final String phone;
  final String? date;
  final String? sourceCustomer;
  final String? address;
  final String? healthNotes;

  Customer({
    this.id,
    required this.name,
    required this.phone,
    this.date,
    this.sourceCustomer,
    this.address,
    this.healthNotes,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      date: json['date'] ?? '',
      sourceCustomer: json['sourceCustomer'] ?? '',
      address: json['address'] ?? '',
      healthNotes: json['healthNotes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'date': date,
      'sourceCustomer': sourceCustomer,
      'address': address,
      'healthNotes': healthNotes,
    };
  }
}
