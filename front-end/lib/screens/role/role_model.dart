class Role {
  final int id;
  final String name;

  Role({required this.id, required this.name});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'],
      name: json[
          'name'], // Khớp với trường 'name' hoặc 'Role_Name' tùy API trả về
    );
  }
}
