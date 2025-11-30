import 'dart:convert';
import 'package:http/http.dart' as http;
import './payment_model.dart';

class PaymentService {
  static const String baseUrl =
      'https://salon-management-system-q35s.onrender.com/api';

  static Future<Payment> createPayment(
      CreatePaymentDto createPaymentDto) async {
    final response = await http.post(
      Uri.parse('$baseUrl/payments'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(createPaymentDto.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Payment.fromJson(responseData);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to create payment: ${errorData['message'] ?? response.body}');
    }
  }

// Thêm vào PaymentService
  static Future<Payment> getPaymentById(int paymentId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/payments/$paymentId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Payment.fromJson(responseData);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to fetch payment: ${errorData['message'] ?? response.body}');
    }
  }

  static Future<List<Payment>> getPaymentsByBill(int billId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/payments?billId=$billId'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Payment.fromJson(json)).toList();
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to fetch payments: ${errorData['message'] ?? response.body}');
    }
  }

  static Future<List<Payment>> getAllPayments() async {
    final response = await http.get(
      Uri.parse('$baseUrl/payments'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Payment.fromJson(json)).toList();
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(
          'Failed to fetch payments: ${errorData['message'] ?? response.body}');
    }
  }
}
