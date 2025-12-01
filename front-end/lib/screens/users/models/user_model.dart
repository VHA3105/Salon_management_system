class User {
  final int? id;
  final String name;
  final String email;
  final String? phone;
  final String? diaChi;
  final int roleId;
  final String? password; // Chỉ dùng khi gửi request tạo mới
  final String? roleName;

  User({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.diaChi,
    required this.roleId,
    this.password,
    this.roleName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      diaChi: json[
          'diaChi'], // Khớp với map("DiaChi") trong Prisma nếu có, hoặc tên biến
      roleId: json['roleId'],

      roleName: json['role'] != null ? json['role']['name'] : 'Unknown',
    );
  }

  // Chuyển từ Object sang JSON (để gửi lên API)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'roleId': roleId,
    };

    if (phone != null && phone!.isNotEmpty) data['phone'] = phone;
    if (diaChi != null && diaChi!.isNotEmpty) data['diaChi'] = diaChi;
    if (password != null && password!.isNotEmpty) data['password'] = password;

    return data;
  }
}
