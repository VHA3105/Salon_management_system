class Customer {
  final int id;
  final String name;
  final String phone;
  final DateTime? date;
  final String source;
  final String address;
  final String healthNotes;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.date,
    this.source = '',
    this.address = '',
    this.healthNotes = '',
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['Customer_ID'],
      name: json['Name_Customer'],
      phone: json['Phone'],
      date: json['Date'] != null ? DateTime.parse(json['Date']) : null,
      source: json['Source_Customer'] ?? '',
      address: json['Address'] ?? '',
      healthNotes: json['Health_Notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'Customer_ID': id,
        'Name_Customer': name,
        'Phone': phone,
        'Date': date?.toIso8601String(),
        'Source_Customer': source,
        'Address': address,
        'Health_Notes': healthNotes,
      };
}
