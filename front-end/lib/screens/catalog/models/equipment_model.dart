class Equipment {
  final String id;
  final String name;
  final String? code;
  final String? type; // ✅ thêm dòng này
  final String? description;
  final String? status;

  Equipment({
    required this.id,
    required this.name,
    this.code,
    this.type, // ✅ thêm dòng này
    this.description,
    this.status,
  });
}
