import 'dart:convert';
import 'package:http/http.dart' as http;
import './bill_model.dart';

class BillService {
  static const String baseUrl =
      'https://salon-management-system-q35s.onrender.com/api';

  static Future<Bill> createBill(CreateBillDto createBillDto) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bills'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(createBillDto.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Bill.fromJson(responseData);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to create bill: ${errorData['message'] ?? response.body}');
    }
  }

  static Future<List<Bill>> getAllBills() async {
    final response = await http.get(
      Uri.parse('$baseUrl/bills'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Bill.fromJson(json)).toList();
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to fetch bills: ${errorData['message'] ?? response.body}');
    }
  }

  static Future<Bill> getBillById(int billId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bills/$billId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Bill.fromJson(responseData);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to fetch bill: ${errorData['message'] ?? response.body}');
    }
  }

  static Future<Bill> cancelBill(int billId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/bills/$billId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Bill.fromJson(responseData);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to cancel bill: ${errorData['message'] ?? response.body}');
    }
  }
}
