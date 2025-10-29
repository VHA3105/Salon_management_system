import 'package:flutter/material.dart';
import '../models/resource_model.dart';

class ResourceProvider with ChangeNotifier {
  final List<Resource> _resources = [
    Resource(id: 1, code: 'P001', name: 'Phòng Massage 01', type: 'Phòng'),
    Resource(id: 2, code: 'P002', name: 'Phòng Massage 02', type: 'Phòng'),
    Resource(id: 3, code: 'TB001', name: 'Máy Xông hơi 01', type: 'Thiết bị'),
    Resource(id: 4, code: 'TB002', name: 'Giường Massage 01', type: 'Thiết bị'),
  ];

  List<Resource> get resources => _resources;

  List<Resource> getRooms() =>
      _resources.where((r) => r.type == 'Phòng').toList();
  List<Resource> getEquipments() =>
      _resources.where((r) => r.type == 'Thiết bị').toList();

  Resource? getById(int id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  String _generateCode(String type) {
    final prefix = type == 'Phòng' ? 'P' : 'TB';
    final sameType =
        _resources.where((r) => r.code.startsWith(prefix)).toList();
    final nextNum = sameType.length + 1;
    return '$prefix${nextNum.toString().padLeft(3, '0')}';
  }

  void addResource(Resource r) {
    final newId = _resources.isNotEmpty ? _resources.last.id + 1 : 1;
    final code = _generateCode(r.type);

    _resources.add(Resource(
      id: newId,
      code: code,
      name: r.name,
      type: r.type,
    ));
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
