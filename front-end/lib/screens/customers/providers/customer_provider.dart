import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
  static const String baseUrl =
      'https://salon-management-system-q35s.onrender.com/api/customers';

  List<Customer> _customers = [];
  String _searchQuery = '';
  int _currentPage = 1;
  final int _pageSize = 5;

  List<Customer> get customers {
    final filtered = _customers
        .where((c) =>
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.phone.contains(_searchQuery))
        .toList();

    final start = (_currentPage - 1) * _pageSize;
    final end = start + _pageSize;
    return filtered.sublist(
      start,
      end > filtered.length ? filtered.length : end,
    );
  }

  int get totalPages {
    final filtered = _customers
        .where((c) =>
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.phone.contains(_searchQuery))
        .toList();
    return (filtered.length / _pageSize).ceil();
  }

  int get currentPage => _currentPage;

  // 🟢 Lấy danh sách khách hàng
  Future<void> fetchCustomers() async {
    final url = Uri.parse(baseUrl); // ✅ đúng endpoint
    try {
      if (kDebugMode) print('🔗 Gửi request GET: $url');
      final response = await http.get(url);

      if (kDebugMode) print('📥 Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _customers = data.map((json) => Customer.fromJson(json)).toList();
        notifyListeners();
      } else {
        throw Exception('❌ Lỗi khi tải khách hàng: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('⚠️ Lỗi kết nối API: $e');
    }
  }

  // 🟢 Thêm khách hàng
  Future<void> addCustomer(Customer customer) async {
    final url = Uri.parse(baseUrl);
    try {
      if (kDebugMode) print('📤 POST -> $url');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(customer.toJson()),
      );

      if (kDebugMode) print('📥 Status: ${response.statusCode}');
      if (response.statusCode == 201 || response.statusCode == 200) {
        final newCustomer = Customer.fromJson(jsonDecode(response.body));
        _customers.add(newCustomer);
        notifyListeners();
      } else {
        throw Exception('❌ Lỗi thêm khách hàng: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Lỗi addCustomer: $e');
    }
  }

  // 🟢 Cập nhật khách hàng
  Future<void> updateCustomer(Customer customer) async {
    if (customer.id == null) return;
    final url = Uri.parse('$baseUrl/${customer.id}');
    try {
      if (kDebugMode) print('📤 PUT -> $url');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(customer.toJson()),
      );

      if (kDebugMode) print('📥 Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final index = _customers.indexWhere((c) => c.id == customer.id);
        if (index != -1) {
          _customers[index] = customer;
          notifyListeners();
        }
      } else {
        throw Exception('❌ Lỗi cập nhật: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Lỗi updateCustomer: $e');
    }
  }

  // 🟢 Xóa khách hàng
  Future<void> deleteCustomer(String id) async {
    final url = Uri.parse('$baseUrl/$id');
    try {
      if (kDebugMode) print('🗑 DELETE -> $url');
      final response = await http.delete(url);

      if (kDebugMode) print('📥 Status: ${response.statusCode}');
      if (response.statusCode == 200 || response.statusCode == 204) {
        _customers.removeWhere((c) => c.id == id);
        notifyListeners();
      } else {
        throw Exception('❌ Lỗi xóa khách hàng: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ Lỗi deleteCustomer: $e');
    }
  }

  // 🟢 Tìm kiếm khách hàng
  void search(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  // 🟢 Phân trang
  void goToPage(int page) {
    _currentPage = page;
    notifyListeners();
  }
}
