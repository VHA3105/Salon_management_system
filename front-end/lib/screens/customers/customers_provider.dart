import 'package:flutter/material.dart';
import 'data/customers_api.dart';
import 'data/customers_model.dart';

class CustomersProvider extends ChangeNotifier {
  final CustomersApi api;
  CustomersProvider({CustomersApi? api}) : api = api ?? CustomersApi();

  List<CustomerModel> items = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    _set(true);
    try {
      items = await api.findAll();
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      _set(false);
    }
  }

  Future<void> search(String q) async {
    _set(true);
    try {
      items = await api.search(q);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      _set(false);
    }
  }

  Future<void> create(CreateCustomerDto dto) async {
    _set(true);
    try {
      final c = await api.create(dto);
      items.add(c);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      _set(false);
    }
  }

  Future<void> update(int id, UpdateCustomerDto dto) async {
    _set(true);
    try {
      final updated = await api.update(id, dto);
      final i = items.indexWhere((x) => x.id == id);
      if (i >= 0) items[i] = updated;
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      _set(false);
    }
  }

  Future<void> remove(int id) async {
    _set(true);
    try {
      await api.remove(id);
      items.removeWhere((x) => x.id == id);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      _set(false);
    }
  }

  void _set(bool v) {
    loading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
