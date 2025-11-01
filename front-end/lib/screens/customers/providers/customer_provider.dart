import 'package:flutter/foundation.dart';
import '../models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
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

  void loadMockData() {
    _customers = List.generate(
      25,
      (i) => Customer(
        id: i + 1,
        name: 'Khách hàng ${i + 1}',
        phone: '090${1000000 + i}',
        date: DateTime.now().subtract(Duration(days: i * 2)),
        source: i % 2 == 0 ? 'Facebook' : 'Tự đến',
        address: 'Địa chỉ ${i + 1}',
        healthNotes: 'Ghi chú sức khỏe ${i + 1}',
      ),
    );
    notifyListeners();
  }

  void addCustomer(Customer customer) {
    _customers.add(customer);
    notifyListeners();
  }

  void updateCustomer(Customer customer) {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      notifyListeners();
    }
  }

  void deleteCustomer(int id) {
    _customers.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  void goToPage(int page) {
    _currentPage = page;
    notifyListeners();
  }
}
