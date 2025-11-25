import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
  // final String baseUrl = "http://192.168.1.11:3000/api";
  final String baseUrl = "http://localhost:3000/api";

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

    if (start >= filtered.length) return [];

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

  // ============================
  // 🔵 LOAD LIST CUSTOMER FROM API
  // ============================
  Future<void> fetchCustomers() async {
    try {
      final url = "$baseUrl/customers";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        _customers = data.map((e) => Customer.fromJson(e)).toList();
        notifyListeners();
      } else {
        throw Exception("Failed to load customers: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Fetch error: $e");
    }
  }

  // ============================
  // 🟢 CREATE CUSTOMER
  // ============================
  Future<bool> addCustomer(Customer customer) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/customers"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(customer.toJson()), // ✔ body giữ nameCustomer
      );

      if (response.statusCode == 201) {
        final newCustomer = Customer.fromJson(jsonDecode(response.body));
        _customers.add(newCustomer);
        notifyListeners();
        return true;
      }

      print("❌ Add failed ${response.statusCode}");
      return false;
    } catch (e) {
      print("❌ Add error: $e");
      return false;
    }
  }

  // ============================
  // 🟡 UPDATE CUSTOMER
  // ============================
  Future<bool> updateCustomer(Customer customer) async {
    try {
      final response = await http.patch(
        Uri.parse("$baseUrl/customers/${customer.id}"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(customer.toJson()),
      );

      if (response.statusCode == 200) {
        final index = _customers.indexWhere((c) => c.id == customer.id);
        if (index != -1) {
          _customers[index] = customer;
          notifyListeners();
        }
        return true;
      }

      print("❌ Update failed ${response.statusCode}");
      return false;
    } catch (e) {
      print("❌ Update error: $e");
      return false;
    }
  }

  // ============================
  // 🔴 DELETE CUSTOMER
  // ============================
  Future<bool> deleteCustomer(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/customers/$id"),
      );

      if (response.statusCode == 200) {
        _customers.removeWhere((c) => c.id == id);
        notifyListeners();
        return true;
      }

      print("❌ Delete failed ${response.statusCode}");
      return false;
    } catch (e) {
      print("❌ Delete error: $e");
      return false;
    }
  }

  // ============================
  // 🔍 SEARCH
  // ============================
  void search(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  // ============================
  // 📄 PAGINATION
  // ============================
  void goToPage(int page) {
    _currentPage = page;
    notifyListeners();
  }
}
