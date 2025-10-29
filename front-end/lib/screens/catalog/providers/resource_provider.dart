import 'package:flutter/material.dart';
import '../models/resource_model.dart';

class ResourceProvider with ChangeNotifier {
  final List<Resource> _resources = [
    Resource(id: 1, name: 'Phòng Massage 01', type: 'Phòng'),
    Resource(id: 2, name: 'Máy Xông hơi 01', type: 'Thiết bị'),
  ];

  List<Resource> get resources => _resources;

  Resource? getById(int id) => _resources.firstWhere((r) => r.id == id,
      orElse: () => Resource(id: 0, name: '', type: ''));

  void addResource(Resource r) {
    _resources.add(r);
    notifyListeners();
  }

  void updateResource(Resource r) {
    final index = _resources.indexWhere((item) => item.id == r.id);
    if (index != -1) {
      _resources[index] = r;
      notifyListeners();
    }
  }

  void deleteResource(int id) {
    _resources.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
