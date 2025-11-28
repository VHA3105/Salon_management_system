class Customer {
  final int? id;
  final String name;
  final String phone;
  final DateTime? date;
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
      id: json['id'],
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      sourceCustomer: json['sourceCustomer'],
      address: json['address'],
      healthNotes: json['healthNotes'],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone,
        'date': date != null
            ? date!.toUtc().toIso8601String().replaceFirstMapped(
                  RegExp(r'\.\d+Z$'),
                  (m) => 'Z', // xoá microseconds
                )
            : null,
        'sourceCustomer': sourceCustomer,
        'address': address,
        'healthNotes': healthNotes,
      };
}
