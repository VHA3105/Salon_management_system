import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/shift_model.dart';

class ShiftService {
  // Thay đổi IP nếu cần (10.0.2.2 cho Android Emulator)
  static const String baseUrl = 'http://localhost:3000/api/shift';

  Future<List<Shift>> getShifts() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Shift.fromJson(item)).toList();
    } else {
      throw Exception('Không thể tải danh sách ca làm');
    }
  }

  Future<Shift> createShift(Shift shift) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(shift.toJson()),
    );
    if (response.statusCode == 201) {
      return Shift.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Tạo ca thất bại: ${response.body}');
    }
  }

  Future<Shift> updateShift(int id, Shift shift) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(shift.toJson()),
    );
    if (response.statusCode == 200) {
      return Shift.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Cập nhật thất bại');
    }
  }

  Future<void> deleteShift(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Xóa thất bại');
    }
  }
}
