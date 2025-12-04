import 'package:flutter/material.dart';
import '../models/salary_model.dart';
import '../services/salary_service.dart';

/// Salary Provider - Manages salary data state
class SalaryProvider extends ChangeNotifier {
  final SalaryService _salaryService = SalaryService();

  List<SalaryRecord> _salaries = [];
  List<DateTime> _availableMonths = [];
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<SalaryRecord> get salaries => _salaries;
  List<DateTime> get availableMonths => _availableMonths;
  DateTime get selectedMonth => _selectedMonth;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get salary summary for current month
  SalarySummary get monthlySummary => SalarySummary.fromRecords(_salaries);

  /// Get filtered salaries by status
  List<SalaryRecord> getSalariesByStatus(SalaryStatus status) {
    return _salaries.where((s) => s.status == status).toList();
  }

  /// Get filtered salaries by payroll workflow status
  List<SalaryRecord> getSalariesByPayrollStatus(PayrollStatus payrollStatus) {
    return _salaries.where((s) => s.payrollStatus == payrollStatus).toList();
  }

  /// Filter by department
  List<SalaryRecord> getSalariesByDepartment(String department) {
    return _salaries
        .where((s) =>
            (s.department ?? '').toLowerCase() == department.toLowerCase())
        .toList();
  }

  /// Search by employee name or id
  List<SalaryRecord> searchSalaries(String query) {
    final q = query.toLowerCase();
    return _salaries
        .where((s) =>
            s.employeeName.toLowerCase().contains(q) ||
            s.employeeId.toLowerCase().contains(q))
        .toList();
  }

  /// Initialize provider and load data
  Future<void> initialize() async {
    await loadAvailableMonths();
    await loadSalariesForMonth(_selectedMonth);
  }

  /// Load available months
  Future<void> loadAvailableMonths() async {
    try {
      _errorMessage = null;
      _availableMonths = await _salaryService.fetchAvailableMonths();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load available months: $e';
      notifyListeners();
    }
  }

  /// Load salaries for specific month
  Future<void> loadSalariesForMonth(DateTime month) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _selectedMonth = month;
      notifyListeners();

      _salaries = await _salaryService.fetchSalariesByMonth(month);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load salaries: $e';
      notifyListeners();
    }
  }

  /// Change selected month and reload data
  Future<void> changeMonth(DateTime month) async {
    await loadSalariesForMonth(month);
  }

  /// Update salary status and refresh list
  Future<void> updateSalaryStatus(
      String salaryId, SalaryStatus newStatus) async {
    try {
      _errorMessage = null;
      final updatedSalary =
          await _salaryService.updateSalaryStatus(salaryId, newStatus);

      // Update local list
      final index = _salaries.indexWhere((s) => s.id == salaryId);
      if (index != -1) {
        _salaries[index] = updatedSalary;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to update salary: $e';
      notifyListeners();
    }
  }

  /// Admin: update salary fields (bonus, penalty, allowance, base, commission)
  Future<void> editSalaryFields(
      String salaryId, Map<String, dynamic> updates) async {
    try {
      _errorMessage = null;
      final updated =
          await _salaryService.updateSalaryFields(salaryId, updates);
      final index = _salaries.indexWhere((s) => s.id == salaryId);
      if (index != -1) {
        _salaries[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to edit salary: $e';
      notifyListeners();
    }
  }

  /// Admin: finalize a salary (mark payroll finalized and lock)
  Future<void> finalizeSalary(String salaryId) async {
    try {
      _errorMessage = null;
      final updated = await _salaryService.finalizeSalary(salaryId);
      final index = _salaries.indexWhere((s) => s.id == salaryId);
      if (index != -1) {
        _salaries[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to finalize salary: $e';
      notifyListeners();
    }
  }

  /// Admin: batch finalize salaries
  Future<void> batchFinalizeSalaries(List<String> salaryIds) async {
    try {
      _errorMessage = null;
      final updatedList = await _salaryService.batchFinalizeSalaries(salaryIds);
      for (final updated in updatedList) {
        final index = _salaries.indexWhere((s) => s.id == updated.id);
        if (index != -1) {
          _salaries[index] = updated;
        }
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to batch finalize salaries: $e';
      notifyListeners();
    }
  }

  /// Mark salary as paid
  Future<void> markAsPaid(String salaryId) async {
    await updateSalaryStatus(salaryId, SalaryStatus.paid);
  }

  /// Approve salary
  Future<void> approveSalary(String salaryId) async {
    await updateSalaryStatus(salaryId, SalaryStatus.approved);
  }

  /// Batch update salaries
  Future<void> batchUpdateSalaries(
    List<String> salaryIds,
    SalaryStatus newStatus,
  ) async {
    try {
      _errorMessage = null;
      final updatedSalaries = await _salaryService.batchUpdateSalaries(
        salaryIds,
        newStatus,
      );

      // Update local list
      for (final updated in updatedSalaries) {
        final index = _salaries.indexWhere((s) => s.id == updated.id);
        if (index != -1) {
          _salaries[index] = updated;
        }
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to batch update salaries: $e';
      notifyListeners();
    }
  }

  /// Get salary by ID
  SalaryRecord? getSalaryById(String salaryId) {
    try {
      return _salaries.firstWhere((s) => s.id == salaryId);
    } catch (e) {
      return null;
    }
  }

  /// Calculate and get adjusted salary
  SalaryRecord getAdjustedSalary(String salaryId) {
    final salary = getSalaryById(salaryId);
    if (salary == null) {
      throw Exception('Salary not found');
    }
    return _salaryService.calculateAdjustedSalary(salary);
  }

  /// Refresh current data
  Future<void> refresh() async {
    await loadSalariesForMonth(_selectedMonth);
  }

  /// Export current month's payroll report (csv bytes)
  Future<List<int>> exportCurrentPayrollReport() async {
    try {
      _errorMessage = null;
      final bytes = await _salaryService.exportPayrollReport(_salaries);
      return bytes;
    } catch (e) {
      _errorMessage = 'Failed to export report: $e';
      notifyListeners();
      rethrow;
    }
  }

  /// Export a single salary record (csv bytes)
  Future<List<int>> exportSalaryRecord(SalaryRecord record) async {
    try {
      _errorMessage = null;
      final bytes = await _salaryService.exportPayrollReport([record]);
      return bytes;
    } catch (e) {
      _errorMessage = 'Failed to export salary record: $e';
      notifyListeners();
      rethrow;
    }
  }
}
