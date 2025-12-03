import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_shift_model.dart';

class UserShiftService {
  // API endpoint - thay đổi IP nếu cần (10.0.2.2 cho Android Emulator)
  static const String baseUrl = 'http://localhost:3001/api';

  /// Lấy danh sách phân ca của nhân viên (gọi API /usershift)
  Future<List<UserShift>> getAllUserShifts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/usershift'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => UserShift.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi tải lịch làm việc: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  /// Lấy lịch làm việc của nhân viên cụ thể
  Future<List<UserShift>> getUserShiftsByUserId(int userId) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl/usershift/user/$userId'));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((item) => UserShift.fromJson(item)).toList();
      } else {
        throw Exception('Lỗi tải lịch làm việc');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }

  /// Phân ca mới
  Future<void> assignShift(int userId, int shiftId, DateTime date) async {
    try {
      final body = {
        'userId': userId,
        'shiftId': shiftId,
        'dayApply':
            DateTime.utc(date.year, date.month, date.day).toIso8601String(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/usershift'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode != 201) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Không thể phân ca');
      }
    } catch (e) {
      throw Exception('Lỗi phân ca: $e');
    }
  }

  /// Xóa phân ca
  Future<void> removeUserShift(int userShiftId) async {
    try {
      final response =
          await http.delete(Uri.parse('$baseUrl/usershift/$userShiftId'));

      if (response.statusCode != 200) {
        throw Exception('Không thể xóa phân ca');
      }
    } catch (e) {
      throw Exception('Lỗi xóa: $e');
    }
  }
}
