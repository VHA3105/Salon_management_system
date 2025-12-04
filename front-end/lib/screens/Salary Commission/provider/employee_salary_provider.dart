import 'package:flutter/material.dart';
import '../models/employee_salary_model.dart';

class EmployeeSalaryProvider extends ChangeNotifier {
  List<EmployeeSalaryInfo> _employees = [];
  List<EmployeeSalaryInfo> _filteredEmployees = [];
  String _searchQuery = '';
  String _filterStatus = 'All'; // All, Paid, Pending, Overdue
  bool _isLoading = false;
  String? _errorMessage;

  List<EmployeeSalaryInfo> get employees => _filteredEmployees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get totalPayrollAmount =>
      _filteredEmployees.fold(0, (sum, emp) => sum + emp.totalSalary);
  int get totalEmployees => _employees.length;
  int get paidCount =>
      _employees.where((e) => e.paymentStatus == 'Paid').length;
  int get pendingCount =>
      _employees.where((e) => e.paymentStatus == 'Pending').length;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));
      _loadMockData();
      _applyFilters();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi khi tải dữ liệu: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadMockData() {
    _employees = [
      EmployeeSalaryInfo(
        employeeId: 'EMP001',
        employeeName: 'Nguyễn Thị Hoa',
        position: 'Kỹ thuật viên chính',
        profileImage: 'https://via.placeholder.com/100?text=Hoa',
        baseSalary: 5000000,
        commission: 1500000,
        deduction: 500000,
        totalSalary: 6000000,
        workDays: 22,
        presentDays: 21,
        paymentStatus: 'Paid',
        lastPaymentDate: DateTime(2025, 11, 1),
        nextPaymentDate: DateTime(2025, 12, 1),
      ),
      EmployeeSalaryInfo(
        employeeId: 'EMP002',
        employeeName: 'Trần Văn An',
        position: 'Kỹ thuật viên',
        profileImage: 'https://via.placeholder.com/100?text=An',
        baseSalary: 4000000,
        commission: 1200000,
        deduction: 400000,
        totalSalary: 4800000,
        workDays: 22,
        presentDays: 22,
        paymentStatus: 'Paid',
        lastPaymentDate: DateTime(2025, 11, 1),
        nextPaymentDate: DateTime(2025, 12, 1),
      ),
      EmployeeSalaryInfo(
        employeeId: 'EMP003',
        employeeName: 'Phạm Thị Linh',
        position: 'Kỹ thuật viên',
        profileImage: 'https://via.placeholder.com/100?text=Linh',
        baseSalary: 3500000,
        commission: 800000,
        deduction: 350000,
        totalSalary: 3950000,
        workDays: 22,
        presentDays: 20,
        paymentStatus: 'Pending',
        lastPaymentDate: DateTime(2025, 10, 1),
        nextPaymentDate: DateTime(2025, 12, 1),
      ),
      EmployeeSalaryInfo(
        employeeId: 'EMP004',
        employeeName: 'Lê Hoàng Minh',
        position: 'Nhân viên phục vụ',
        profileImage: 'https://via.placeholder.com/100?text=Minh',
        baseSalary: 3000000,
        commission: 600000,
        deduction: 300000,
        totalSalary: 3300000,
        workDays: 22,
        presentDays: 22,
        paymentStatus: 'Paid',
        lastPaymentDate: DateTime(2025, 11, 1),
        nextPaymentDate: DateTime(2025, 12, 1),
      ),
      EmployeeSalaryInfo(
        employeeId: 'EMP005',
        employeeName: 'Võ Thị Thu Hương',
        position: 'Kỹ thuật viên',
        profileImage: 'https://via.placeholder.com/100?text=Huong',
        baseSalary: 4000000,
        commission: 1100000,
        deduction: 410000,
        totalSalary: 4690000,
        workDays: 22,
        presentDays: 19,
        paymentStatus: 'Overdue',
        lastPaymentDate: DateTime(2025, 10, 1),
        nextPaymentDate: DateTime(2025, 11, 1),
      ),
    ];
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setFilterStatus(String status) {
    _filterStatus = status;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredEmployees = _employees.where((employee) {
      final matchesSearch = _searchQuery.isEmpty ||
          employee.employeeName
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          employee.employeeId
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());

      final matchesStatus =
          _filterStatus == 'All' || employee.paymentStatus == _filterStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    notifyListeners();
  }

  Future<void> processPayment(String employeeId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1000));
      final index = _employees.indexWhere((e) => e.employeeId == employeeId);
      if (index != -1) {
        final employee = _employees[index];
        _employees[index] = EmployeeSalaryInfo(
          employeeId: employee.employeeId,
          employeeName: employee.employeeName,
          position: employee.position,
          profileImage: employee.profileImage,
          baseSalary: employee.baseSalary,
          commission: employee.commission,
          deduction: employee.deduction,
          totalSalary: employee.totalSalary,
          workDays: employee.workDays,
          presentDays: employee.presentDays,
          paymentStatus: 'Paid',
          lastPaymentDate: DateTime.now(),
          nextPaymentDate: DateTime.now().add(const Duration(days: 30)),
        );
        _applyFilters();
      }
    } catch (e) {
      _errorMessage = 'Lỗi khi xử lý thanh toán: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
