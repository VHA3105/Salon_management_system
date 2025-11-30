import 'package:flutter/foundation.dart';
import 'package:management/screens/resource/models/resource_model.dart';

class ResourceProvider extends ChangeNotifier {
  // 🔹 Dữ liệu mẫu ban đầu
  final List<Resource> _resources = [
    Resource(
        id: 1, code: 'R001', name: 'Phòng Massage 01', type: 'Phòng massage'),
    Resource(
        id: 2, code: 'R002', name: 'Phòng Gội đầu 01', type: 'Phòng gội đầu'),
    Resource(id: 3, code: 'E001', name: 'Máy Xông hơi 01', type: 'Thiết bị'),
    Resource(id: 4, code: 'E002', name: 'Giường Massage 01', type: 'Thiết bị'),
  ];

  List<Resource> get resources => List.unmodifiable(_resources);

  // 🔹 Lấy danh sách phòng
  List<Resource> getRooms() {
    return _resources
        .where((r) => r.type.toLowerCase().contains('phòng'))
        .toList();
  }

  // 🔹 Lấy danh sách thiết bị
  List<Resource> getEquipments() {
    return _resources.where((r) => r.type.toLowerCase() == 'thiết bị').toList();
  }

  // 🔹 Thêm tài nguyên mới
  void addResource(Resource r) {
    final newId = _resources.isNotEmpty ? _resources.last.id + 1 : 1;
    final newCode = 'R${newId.toString().padLeft(3, '0')}';

    final newResource = Resource(
      id: newId,
      code: newCode,
      name: r.name,
      type: r.type,
    );

    _resources.add(newResource);
    notifyListeners();
  }

  // 🔹 Cập nhật tài nguyên
  void updateResource(Resource updated) {
    final index = _resources.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _resources[index] = updated;
      notifyListeners();
    }
  }

  // 🔹 Xóa tài nguyên
  void deleteResource(int id) {
    _resources.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  // 🔹 Lấy tài nguyên theo ID
  Resource? getById(int id) {
    try {
      return _resources.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }
}
