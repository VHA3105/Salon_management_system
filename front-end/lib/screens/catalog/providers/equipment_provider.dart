import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/equipment_model.dart';

class EquipmentProvider with ChangeNotifier {
  final List<Equipment> _equipments = [];

  List<Equipment> get equipments => _equipments;

  // ✅ Lấy toàn bộ danh sách thiết bị
  List<Equipment> getAllEquipments() {
    return [..._equipments];
  }

  // ✅ Lấy thiết bị theo ID (chính là hàm đang báo lỗi)
  Equipment? getEquipmentById(String id) {
    try {
      return _equipments.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  // ✅ Thêm thiết bị mới
  void addEquipment(Equipment equipment) {
    /* final newEquipment = Equipment(
      id: const Uuid().v4(),
      name: equipment.name,
      description: equipment.description,
      status: equipment.status,
    );*/
    _equipments.add(equipment);
    notifyListeners();
  }

  // ✅ Cập nhật thiết bị
  void updateEquipment(Equipment updatedEquipment) {
    final index = _equipments.indexWhere((eq) => eq.id == updatedEquipment.id);
    if (index != -1) {
      _equipments[index] = updatedEquipment;
      notifyListeners();
    }
  }

  // ✅ Xóa thiết bị
  void deleteEquipment(String id) {
    _equipments.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
