class Product {
  final int? id;
  final String name;
  final String? calculation; // Đơn vị tính
  final int? minThreshold; // Ngưỡng tối thiểu

  Product({
    this.id,
    required this.name,
    this.calculation,
    this.minThreshold,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '', // Phòng trường hợp null
      calculation: json['calculation'],
      minThreshold: json['minThreshold'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
    };

    // Chỉ gửi các trường optional nếu có dữ liệu
    if (calculation != null && calculation!.isNotEmpty) {
      data['calculation'] = calculation;
    }

    if (minThreshold != null) {
      data['minThreshold'] = minThreshold;
    }

    return data;
  }
}
