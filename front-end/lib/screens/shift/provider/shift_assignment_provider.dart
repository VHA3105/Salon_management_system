import 'package:flutter/material.dart';
import '../models/shift_model.dart';

class ShiftAssignmentProvider extends ChangeNotifier {
  final List<ShiftAssignment> _assignments = [];
  int _nextId = 1;

  ShiftAssignmentProvider() {
    _initializeSampleData();
  }

  void _initializeSampleData() {
    // Tạo dữ liệu mẫu để hiển thị ban đầu
    final employees = ShiftAssignment.sampleEmployees;
    final now = DateTime.now();
    int id = 1;

    // Gán nhân viên vào các ca trong tuần
    for (int i = 0; i < 5; i++) {
      final date = now.add(Duration(days: i));
      for (int j = 0; j < 3; j++) {
        if (employees.length > j) {
          _assignments.add(
            ShiftAssignment(
              id: id++,
              shift: Shift.sampleShifts[j],
              employee: employees[j],
              date: date,
              status: 'scheduled',
            ),
          );
        }
      }
    }
    _nextId = id;
  }

  List<ShiftAssignment> get assignments => List.from(_assignments);

  // Thêm phân công ca mới
  void addAssignment(ShiftAssignment assignment) {
    final newAssignment = assignment.copyWith(id: _nextId++);
    _assignments.add(newAssignment);
    notifyListeners();
  }

  // Cập nhật phân công ca
  void updateAssignment(ShiftAssignment assignment) {
    final index = _assignments.indexWhere((a) => a.id == assignment.id);
    if (index != -1) {
      _assignments[index] = assignment;
      notifyListeners();
    }
  }

  // Xóa phân công ca
  void deleteAssignment(int id) {
    _assignments.removeWhere((assignment) => assignment.id == id);
    notifyListeners();
  }

  // Lấy phân công ca theo ID
  ShiftAssignment? getAssignmentById(int id) {
    try {
      return _assignments.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  // Lấy danh sách phân công theo ngày
  List<ShiftAssignment> getAssignmentsByDate(DateTime date) {
    return _assignments
        .where((a) =>
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .toList();
  }

  // Lấy danh sách phân công theo nhân viên
  List<ShiftAssignment> getAssignmentsByEmployee(int employeeId) {
    return _assignments.where((a) => a.employee.id == employeeId).toList();
  }

  // Lấy danh sách phân công theo ca
  List<ShiftAssignment> getAssignmentsByShift(int shiftId) {
    return _assignments.where((a) => a.shift.id == shiftId).toList();
  }

  // Cập nhật trạng thái phân công
  void updateAssignmentStatus(int id, String status) {
    final assignment = getAssignmentById(id);
    if (assignment != null) {
      updateAssignment(assignment.copyWith(status: status));
    }
  }

  // Check in
  void checkIn(int assignmentId) {
    final assignment = getAssignmentById(assignmentId);
    if (assignment != null) {
      final now = TimeOfDay.now();
      updateAssignment(
        assignment.copyWith(
          checkIn: now,
          status: 'checked_in',
        ),
      );
    }
  }

  // Check out
  void checkOut(int assignmentId) {
    final assignment = getAssignmentById(assignmentId);
    if (assignment != null) {
      final now = TimeOfDay.now();
      updateAssignment(
        assignment.copyWith(
          checkOut: now,
          status: 'completed',
        ),
      );
    }
  }

  // Đánh dấu vắng mặt
  void markAbsent(int assignmentId) {
    final assignment = getAssignmentById(assignmentId);
    if (assignment != null) {
      updateAssignment(assignment.copyWith(status: 'absent'));
    }
  }

  // Thống kê
  int get totalAssignments => _assignments.length;

  int getCompletedCount() =>
      _assignments.where((a) => a.status == 'completed').length;

  int getCheckedInCount() =>
      _assignments.where((a) => a.status == 'checked_in').length;

  int getScheduledCount() =>
      _assignments.where((a) => a.status == 'scheduled').length;

  int getAbsentCount() =>
      _assignments.where((a) => a.status == 'absent').length;

  // Tìm kiếm phân công
  List<ShiftAssignment> searchAssignments(String query) {
    if (query.isEmpty) return _assignments;
    final lowerQuery = query.toLowerCase();
    return _assignments
        .where((a) =>
            a.employee.name.toLowerCase().contains(lowerQuery) ||
            a.employee.role.toLowerCase().contains(lowerQuery) ||
            a.shift.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  // Sắp xếp theo ngày
  void sortByDate() {
    _assignments.sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
  }

  // Sắp xếp theo nhân viên
  void sortByEmployee() {
    _assignments.sort((a, b) => a.employee.name.compareTo(b.employee.name));
    notifyListeners();
  }

  // Sắp xếp theo ca
  void sortByShift() {
    _assignments.sort((a, b) {
      final aStart = a.shift.startTime.hour * 60 + a.shift.startTime.minute;
      final bStart = b.shift.startTime.hour * 60 + b.shift.startTime.minute;
      return aStart.compareTo(bStart);
    });
    notifyListeners();
  }
}
