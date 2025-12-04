import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/salary_model.dart';

class SalaryService {
  static const String baseUrl = 'http://localhost:3000/api';
  final http.Client _client = http.Client();

  Future<List<SalaryRecord>> fetchSalariesByMonth(DateTime month) async {
    try {
      final uri = Uri.parse('$baseUrl/salaries').replace(queryParameters: {
        'year': month.year.toString(),
        'month': month.month.toString(),
      });

      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        return data
            .map((item) => SalaryRecord.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to fetch salaries');
    } catch (e) {
      // Fallback to mock data for development
      return _getMockSalaryData(month);
    }
  }

  /// Fetch salary summary for a specific month
  Future<SalarySummary> fetchMonthlySummary(DateTime month) async {
    try {
      final salaries = await fetchSalariesByMonth(month);
      return SalarySummary.fromRecords(salaries);
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch single salary record by ID
  Future<SalaryRecord> fetchSalaryById(String salaryId) async {
    try {
      final response =
          await _client.get(Uri.parse('$baseUrl/salaries/$salaryId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return SalaryRecord.fromJson(jsonData['data']);
      }
      throw Exception('Failed to fetch salary record');
    } catch (e) {
      rethrow;
    }
  }

  /// Update salary status (e.g., mark as paid)
  Future<SalaryRecord> updateSalaryStatus(
    String salaryId,
    SalaryStatus newStatus,
  ) async {
    try {
      final response = await _client.patch(
        Uri.parse('$baseUrl/salaries/$salaryId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'status': newStatus.toString().split('.').last,
          'paidDate': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return SalaryRecord.fromJson(jsonData['data']);
      }
      throw Exception('Failed to update salary status');
    } catch (e) {
      rethrow;
    }
  }

  /// Approve salary for payment
  Future<SalaryRecord> approveSalary(String salaryId) async {
    return updateSalaryStatus(salaryId, SalaryStatus.approved);
  }

  /// Mark salary as paid
  Future<SalaryRecord> markAsPaid(String salaryId) async {
    return updateSalaryStatus(salaryId, SalaryStatus.paid);
  }

  /// Batch update salaries (approve or pay multiple at once)
  Future<List<SalaryRecord>> batchUpdateSalaries(
    List<String> salaryIds,
    SalaryStatus newStatus,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/salaries/batch-update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'ids': salaryIds,
          'status': newStatus.toString().split('.').last,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        return data
            .map((item) => SalaryRecord.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to batch update salaries');
    } catch (e) {
      rethrow;
    }
  }

  /// Calculate salary adjustments based on work days
  SalaryRecord calculateAdjustedSalary(SalaryRecord record) {
    final adjustedBase = record.baseSalary * record.effectiveRate;
    final adjustedCommission = record.commission * record.effectiveRate;
    final adjustedTotal = adjustedBase +
        adjustedCommission +
        record.bonus +
        record.allowance +
        record.kpiBonus -
        record.penalty -
        record.deduction;

    return record.copyWith(totalSalary: adjustedTotal);
  }

  /// Recalculate payroll for a list of records (apply formula)
  List<SalaryRecord> calculatePayrollForMonth(List<SalaryRecord> records) {
    return records.map((r) => calculateAdjustedSalary(r)).toList();
  }

  /// Update salary fields (admin override)
  Future<SalaryRecord> updateSalaryFields(
      String salaryId, Map<String, dynamic> updates) async {
    try {
      final response = await _client.patch(
        Uri.parse('$baseUrl/salaries/$salaryId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(updates),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return SalaryRecord.fromJson(jsonData['data']);
      }
      throw Exception('Failed to update salary fields');
    } catch (e) {
      rethrow;
    }
  }

  /// Finalize payroll for a month or single salary
  Future<SalaryRecord> finalizeSalary(String salaryId) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/salaries/$salaryId/finalize'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return SalaryRecord.fromJson(jsonData['data']);
      }
      throw Exception('Failed to finalize salary');
    } catch (e) {
      rethrow;
    }
  }

  /// Batch finalize payroll records
  Future<List<SalaryRecord>> batchFinalizeSalaries(
      List<String> salaryIds) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/salaries/batch-finalize'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'ids': salaryIds}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        return data
            .map((item) => SalaryRecord.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to batch finalize salaries');
    } catch (e) {
      rethrow;
    }
  }

  /// Export payroll report - returns bytes (CSV) as fallback
  Future<List<int>> exportPayrollReport(List<SalaryRecord> records,
      {String format = 'csv'}) async {
    // For now produce a simple CSV in-memory
    final headers = [
      'Employee',
      'EmployeeId',
      'Role',
      'Department',
      'Base',
      'Commission',
      'Bonus',
      'Allowance',
      'Penalty',
      'KPI',
      'Total'
    ];
    final rows = <String>[];
    rows.add(headers.join(','));
    for (final r in records) {
      rows.add([
        '"${r.employeeName}"',
        r.employeeId,
        r.role,
        r.department ?? '',
        r.baseSalary.toStringAsFixed(0),
        r.commission.toStringAsFixed(0),
        r.bonus.toStringAsFixed(0),
        r.allowance.toStringAsFixed(0),
        r.penalty.toStringAsFixed(0),
        r.kpiBonus.toStringAsFixed(0),
        r.totalSalary.toStringAsFixed(0),
      ].join(','));
    }
    final csv = rows.join('\n');
    return utf8.encode(csv);
  }

  /// Get available months for salary records
  Future<List<DateTime>> fetchAvailableMonths() async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/salaries/months'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        return data.map((month) => DateTime.parse(month as String)).toList();
      }
      return _getMockAvailableMonths();
    } catch (e) {
      return _getMockAvailableMonths();
    }
  }

  // Mock data for development/testing
  List<SalaryRecord> _getMockSalaryData(DateTime month) {
    return [
      SalaryRecord(
        id: '1',
        employeeName: 'Nguyễn Văn A',
        employeeId: 'EMP001',
        role: 'Kỹ thuật viên',
        avatar: 'https://via.placeholder.com/150',
        department: 'Kỹ thuật',
        baseSalary: 8000000,
        commission: 2500000,
        bonus: 500000,
        allowance: 200000,
        deduction: 200000,
        penalty: 0,
        totalSalary: 10800000,
        workDays: 26,
        totalDays: 26,
        workHours: 200.0,
        shifts: ['Sáng', 'Chiều'],
        kpiBonus: 100000,
        totalRevenue: 15000000,
        serviceBreakdown: [
          // example breakdown
          ServiceRevenue(
              serviceId: 'S1',
              serviceName: 'Cắt tóc',
              revenue: 8000000,
              commission: 2000000),
          ServiceRevenue(
              serviceId: 'S2',
              serviceName: 'Nhuộm',
              revenue: 7000000,
              commission: 500000),
        ],
        status: SalaryStatus.paid,
        payrollStatus: PayrollStatus.finalized,
        month: month,
        paidDate: DateTime.now(),
        finalizedDate: DateTime.now(),
        isLocked: true,
      ),
      SalaryRecord(
        id: '2',
        employeeName: 'Trần Thị B',
        employeeId: 'EMP002',
        role: 'Quản lý',
        avatar: 'https://via.placeholder.com/150',
        department: 'Quản lý',
        baseSalary: 15000000,
        commission: 0,
        bonus: 1000000,
        allowance: 500000,
        deduction: 0,
        penalty: 0,
        totalSalary: 16000000,
        workDays: 26,
        totalDays: 26,
        workHours: 180.0,
        shifts: ['Sáng'],
        kpiBonus: 200000,
        totalRevenue: 20000000,
        serviceBreakdown: [],
        status: SalaryStatus.paid,
        payrollStatus: PayrollStatus.finalized,
        month: month,
        paidDate: DateTime.now(),
        finalizedDate: DateTime.now(),
        isLocked: true,
      ),
      SalaryRecord(
        id: '3',
        employeeName: 'Lê Văn C',
        employeeId: 'EMP003',
        role: 'Kỹ thuật viên',
        avatar: 'https://via.placeholder.com/150',
        department: 'Kỹ thuật',
        baseSalary: 7000000,
        commission: 1800000,
        bonus: 0,
        allowance: 0,
        deduction: 500000,
        penalty: 100000,
        totalSalary: 8300000,
        workDays: 24,
        totalDays: 26,
        workHours: 160.0,
        shifts: ['Chiều'],
        kpiBonus: 0,
        totalRevenue: 9000000,
        serviceBreakdown: [
          ServiceRevenue(
              serviceId: 'S3',
              serviceName: 'Gội đầu',
              revenue: 2000000,
              commission: 100000)
        ],
        status: SalaryStatus.pending,
        payrollStatus: PayrollStatus.processing,
        month: month,
      ),
    ];
  }

  List<DateTime> _getMockAvailableMonths() {
    final now = DateTime.now();
    return List.generate(
      12,
      (index) => DateTime(now.year, now.month - index),
    ).reversed.toList();
  }
}
