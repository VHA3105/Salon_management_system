import 'package:flutter/material.dart';
import '../models/employee_salary_model.dart';

class EmployeeSalaryDetailProvider extends ChangeNotifier {
  late DateTime _selectedMonth;
  int _selectedTabIndex = 0;

  // Mock data
  late SalaryBreakdown _currentMonthData;
  late CommissionDetail _commissionData;
  List<SalaryBreakdown> _salaryHistory = [];

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  DateTime get selectedMonth => _selectedMonth;
  int get selectedTabIndex => _selectedTabIndex;
  SalaryBreakdown get currentMonthData => _currentMonthData;
  CommissionDetail get commissionData => _commissionData;
  List<SalaryBreakdown> get salaryHistory => _salaryHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize provider với employeeId
  EmployeeSalaryDetailProvider({required String employeeId}) {
    _selectedMonth = DateTime.now();
    _loadMockData(employeeId);
  }

  /// Tải dữ liệu mẫu cho nhân viên
  void _loadMockData(String employeeId) {
    _isLoading = true;
    notifyListeners();

    try {
      // Mock data cho tháng hiện tại
      _currentMonthData = SalaryBreakdown(
        employeeId: employeeId,
        month: _selectedMonth,
        baseSalary: 5000000,
        allowance: 500000,
        bonus: 1000000,
        commission: 1500000,
        totalEarnings: 8000000,
        insuranceDeduction: 400000,
        taxDeduction: 300000,
        otherDeduction: 200000,
        totalDeduction: 900000,
        netSalary: 7100000,
        notes: 'Lương tháng ${_selectedMonth.month}/${_selectedMonth.year}',
      );

      // Mock commission data
      _commissionData = CommissionDetail(
        employeeId: employeeId,
        month: _selectedMonth,
        serviceRevenue: 15000000,
        commissionRate: 0.1,
        totalCommission: 1500000,
        items: [
          CommissionItem(
            serviceName: 'Chăm sóc da',
            serviceCount: 10,
            serviceValue: 5000000,
            commissionAmount: 500000,
          ),
          CommissionItem(
            serviceName: 'Triệt lông',
            serviceCount: 8,
            serviceValue: 8000000,
            commissionAmount: 960000,
          ),
          CommissionItem(
            serviceName: 'Massage',
            serviceCount: 5,
            serviceValue: 2000000,
            commissionAmount: 40000,
          ),
        ],
      );

      // Mock salary history
      _salaryHistory = [
        SalaryBreakdown(
          employeeId: employeeId,
          month: DateTime(_selectedMonth.year, _selectedMonth.month - 1),
          baseSalary: 5000000,
          allowance: 500000,
          bonus: 800000,
          commission: 1400000,
          totalEarnings: 7700000,
          insuranceDeduction: 400000,
          taxDeduction: 300000,
          otherDeduction: 200000,
          totalDeduction: 900000,
          netSalary: 6800000,
          notes: 'Tháng trước',
        ),
        SalaryBreakdown(
          employeeId: employeeId,
          month: DateTime(_selectedMonth.year, _selectedMonth.month - 2),
          baseSalary: 5000000,
          allowance: 500000,
          bonus: 900000,
          commission: 1300000,
          totalEarnings: 7700000,
          insuranceDeduction: 400000,
          taxDeduction: 300000,
          otherDeduction: 200000,
          totalDeduction: 900000,
          netSalary: 6800000,
          notes: 'Tháng trước nữa',
        ),
      ];

      _isLoading = false;
      _errorMessage = null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Lỗi tải dữ liệu: $e';
    }
    notifyListeners();
  }

  /// Đổi tháng
  void changeMonth(DateTime newMonth) {
    _selectedMonth = newMonth;
    _loadMockData(_currentMonthData.employeeId);
  }

  /// Đổi tab
  void setTabIndex(int index) {
    _selectedTabIndex = index;
    notifyListeners();
  }

  /// Export PDF (mock)
  Future<void> exportPDF() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      _isLoading = false;
      _errorMessage = null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Lỗi xuất PDF: $e';
    }
    notifyListeners();
  }

  /// Export Excel (mock)
  Future<void> exportExcel() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      _isLoading = false;
      _errorMessage = null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Lỗi xuất Excel: $e';
    }
    notifyListeners();
  }
}
