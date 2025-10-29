import 'package:flutter/material.dart';
import '../models/resource_model.dart';

class ResourceProvider with ChangeNotifier {
  final List<Resource> _resources = [
    Resource(id: 1, name: 'Phòng Massage 01', type: 'Phòng'),
    Resource(id: 2, name: 'Phòng Massage 02', type: 'Phòng'),
    Resource(id: 3, name: 'Máy Xông hơi 01', type: 'Thiết bị'),
    Resource(id: 4, name: 'Giường Massage 01', type: 'Thiết bị'),
  ];

  // 👉 Getter danh sách tất cả tài nguyên
  List<Resource> get resources => _resources;

  // 👉 Lấy danh sách phòng
  List<Resource> getRooms() {
    return _resources.where((r) => r.type == 'Phòng').toList();
  }

  // 👉 Lấy danh sách thiết bị
  List<Resource> getEquipments() {
    return _resources.where((r) => r.type == 'Thiết bị').toList();
  }

  // 👉 Lấy tài nguyên theo ID
  Resource? getById(int id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  // 👉 Thêm tài nguyên mới
  void addResource(Resource r) {
    // Tạo ID tự tăng đơn giản
    final newId = _resources.isNotEmpty ? _resources.last.id + 1 : 1;
    _resources.add(Resource(id: newId, name: r.name, type: r.type));
    notifyListeners();
  }

  // 👉 Cập nhật tài nguyên
  void updateResource(Resource r) {
    final index = _resources.indexWhere((item) => item.id == r.id);
    if (index != -1) {
      _resources[index] = r;
      notifyListeners();
    }
  }

  // 👉 Xoá tài nguyên
  void deleteResource(int id) {
    _resources.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
