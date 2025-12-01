import 'package:flutter/material.dart';
import 'data/resources_api.dart';

class ResourcesProvider extends ChangeNotifier {
  final ResourcesApi api;
  ResourcesProvider({ResourcesApi? api}) : api = api ?? ResourcesApi();

  List<ResourceModel> items = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    _setLoading(true);
    try {
      items = await api.findAll();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> create(CreateResourceDto dto) async {
    _setLoading(true);
    try {
      final created = await api.create(dto);
      items.add(created);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> update(int id, UpdateResourceDto dto) async {
    _setLoading(true);
    try {
      final updated = await api.update(id, dto);
      final i = items.indexWhere((x) => x.id == id);
      if (i >= 0) items[i] = updated;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> remove(int id) async {
    _setLoading(true);
    try {
      await api.remove(id);
      items.removeWhere((x) => x.id == id);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    loading = v;
    notifyListeners();
  }

  void _setError(String? msg) {
    error = msg;
    notifyListeners();
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
