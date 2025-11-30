class Resource {
  final int id;
  final String code;
  final String name;
  final String type;

  Resource({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: json['Resource_ID'],
      code: json['Resource_Code'] ?? '',
      name: json['Resource_Name'],
      type: json['Type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Resource_ID': id,
      'Resource_Code': code,
      'Resource_Name': name,
      'Type': type,
    };
  }
}
