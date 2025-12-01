// lib/services/user_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:management/screens/role/role_model.dart';
import '../models/user_model.dart';

class UserService {
  // Đổi localhost thành 10.0.2.2 nếu chạy trên Android Emulator
  // Hoặc dùng địa chỉ IP LAN (VD: 192.168.1.x) nếu chạy trên thiết bị thật
  static const String apiUrl = 'http://localhost:3000/api';
  String get userUrl => '$apiUrl/users';
  String get roleUrl => '$apiUrl/roles';

  // 1. Lấy danh sách users
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(userUrl));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => User.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load users');
    }
  }

  Future<List<Role>> getRoles() async {
    final response = await http.get(Uri.parse(roleUrl));

    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Role.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load roles');
    }
  }

  // 2. Tạo user mới
  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse(userUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user: ${response.body}');
    }
  }

  // 3. Cập nhật user
  Future<User> updateUser(int id, User user) async {
    final response = await http.patch(
      Uri.parse('$userUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update user');
    }
  }

  // 4. Xóa user
  Future<void> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$userUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }
}
