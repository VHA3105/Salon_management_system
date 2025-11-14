class Customer {
  final String? id;
  final String name;
  final String phone;
  final String? email;
  final String? source; // ✅ thêm dòng này

  Customer({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.source, // ✅
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      source: json['source'] ?? '', // ✅ thêm dòng này
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'source': source, // ✅ thêm dòng này
    };
  }
}
