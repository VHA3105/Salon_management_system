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
}
