import 'package:flutter/material.dart';
import '../models/shift_model.dart';

class ShiftProvider extends ChangeNotifier {
  List<Shift> _shifts = [];
  int _nextId = 6; // Bắt đầu từ ID 6 vì sample có 5 ca
  String _searchQuery = '';
  String _sortBy = 'startTime'; // 'startTime' hoặc 'name'

  ShiftProvider() {
    // Khởi tạo với dữ liệu mẫu
    _shifts = List.from(Shift.sampleShifts);
  }

  List<Shift> get shifts => List.from(_shifts);

  String get searchQuery => _searchQuery;

  String get sortBy => _sortBy;

  // Cập nhật search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Thay đổi loại sắp xếp
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    if (sortBy == 'startTime') {
      sortByStartTime();
    } else if (sortBy == 'name') {
      sortByName();
    }
  }

  // Thêm ca mới
  void addShift(Shift shift) {
    final newShift = shift.copyWith(id: _nextId++);
    _shifts.add(newShift);
    notifyListeners();
  }

  // Cập nhật ca
  void updateShift(Shift shift) {
    final index = _shifts.indexWhere((s) => s.id == shift.id);
    if (index != -1) {
      _shifts[index] = shift;
      notifyListeners();
    }
  }

  // Xóa ca
  void deleteShift(int id) {
    _shifts.removeWhere((shift) => shift.id == id);
    notifyListeners();
  }

  // Lấy ca theo ID
  Shift? getShiftById(int id) {
    try {
      return _shifts.firstWhere((shift) => shift.id == id);
    } catch (e) {
      return null;
    }
  }

  // Lọc ca theo loại
  List<Shift> get regularShifts =>
      _shifts.where((shift) => !shift.isOvertime).toList();

  List<Shift> get overtimeShifts =>
      _shifts.where((shift) => shift.isOvertime).toList();

  // Thống kê
  int get totalShifts => _shifts.length;
  int get totalOvertimeShifts => overtimeShifts.length;
  double get totalWorkingHours {
    return _shifts.fold(0, (sum, shift) => sum + shift.totalHours);
  }

  // Tìm kiếm ca theo tên
  List<Shift> searchShifts(String query) {
    if (query.isEmpty) return _shifts;
    return _shifts
        .where(
            (shift) => shift.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // Sắp xếp ca theo giờ bắt đầu
  void sortByStartTime() {
    _shifts.sort((a, b) {
      final aStart = a.startTime.hour * 60 + a.startTime.minute;
      final bStart = b.startTime.hour * 60 + b.startTime.minute;
      return aStart.compareTo(bStart);
    });
    _sortBy = 'startTime';
    notifyListeners();
  }

  // Sắp xếp ca theo tên
  void sortByName() {
    _shifts.sort((a, b) => a.name.compareTo(b.name));
    _sortBy = 'name';
    notifyListeners();
  }

  // Lọc ca theo tìm kiếm
  List<Shift> getFilteredShifts() {
    if (_searchQuery.isEmpty) return shifts;
    return shifts
        .where((shift) =>
            shift.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  // Lấy ca thường
  List<Shift> getRegularShifts() =>
      _shifts.where((shift) => !shift.isOvertime).toList();

  // Lấy ca tăng ca
  List<Shift> getOvertimeShifts() =>
      _shifts.where((shift) => shift.isOvertime).toList();
}
