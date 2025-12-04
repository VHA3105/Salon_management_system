import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/salary_config_model.dart';

class SalaryConfigService {
  static const String _baseUrl = 'http://localhost:3000/api';
  final http.Client _httpClient = http.Client();

  // Lazy initialization of mock data
  late final List<SalaryConfig> _mockConfigs = _initMockConfigs();

  List<SalaryConfig> _initMockConfigs() {
    return [
      SalaryConfig(
        id: '1',
        group: EmployeeGroup.receptionist,
        baseSalaryPerHour: 50000,
        commissionRates: [
          CommissionRate(
            serviceId: 's1',
            serviceName: 'Cắt tóc',
            rate: 5,
          ),
          CommissionRate(
            serviceId: 's2',
            serviceName: 'Nhuộm tóc',
            rate: 8,
          ),
        ],
        allowances: [
          Allowance(
            id: 'a1',
            name: 'Phụ cấp ăn',
            amount: 200000,
            description: 'Hỗ trợ ăn trưa',
          ),
        ],
        deductions: [],
        createdAt: DateTime.now(),
        isActive: true,
      ),
      SalaryConfig(
        id: '2',
        group: EmployeeGroup.technician,
        baseSalaryPerHour: 80000,
        commissionRates: [
          CommissionRate(
            serviceId: 's3',
            serviceName: 'Gội đầu',
            rate: 10,
          ),
          CommissionRate(
            serviceId: 's4',
            serviceName: 'Chăm sóc da',
            rate: 12,
          ),
        ],
        allowances: [
          Allowance(
            id: 'a2',
            name: 'Phụ cấp chuyên môn',
            amount: 300000,
            description: 'Chứng chỉ chuyên môn',
          ),
          Allowance(
            id: 'a3',
            name: 'Phụ cấp ca tối',
            amount: 150000,
            description: 'Làm việc ca tối',
          ),
        ],
        deductions: [
          Deduction(
            id: 'd1',
            name: 'Phạt đi muộn',
            amount: 50000,
            description: 'Mỗi lần đi muộn',
          ),
        ],
        createdAt: DateTime.now(),
        isActive: true,
      ),
    ];
  }

  /// Get all salary configs
  Future<List<SalaryConfig>> getAllConfigs() async {
    try {
      final response = await _httpClient.get(
        Uri.parse('$_baseUrl/salary-configs'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => SalaryConfig.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch salary configs');
      }
    } catch (e) {
      // Return mock data on error
      return Future.delayed(
          const Duration(milliseconds: 500), () => _mockConfigs);
    }
  }

  /// Get config by employee group
  Future<SalaryConfig?> getConfigByGroup(EmployeeGroup group) async {
    try {
      final response = await _httpClient.get(
        Uri.parse('$_baseUrl/salary-configs/group/${group.name}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      }
    } catch (e) {
      // Return mock data on error
      final mockConfig = _mockConfigs.firstWhere(
        (c) => c.group == group,
        orElse: () => SalaryConfig(
          id: 'default',
          group: group,
          baseSalaryPerHour: 50000,
          createdAt: DateTime.now(),
        ),
      );
      return mockConfig;
    }
    return null;
  }

  /// Create new salary config
  Future<SalaryConfig> createConfig(SalaryConfig config) async {
    try {
      final response = await _httpClient.post(
        Uri.parse('$_baseUrl/salary-configs'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(config.toJson()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to create salary config');
      }
    } catch (e) {
      // Simulate creation with mock
      final newConfig = config.copyWith(
        updatedAt: DateTime.now(),
      );
      _mockConfigs.add(newConfig);
      return Future.delayed(
        const Duration(milliseconds: 300),
        () => newConfig,
      );
    }
  }

  /// Update salary config
  Future<SalaryConfig> updateConfig(String id, SalaryConfig config) async {
    try {
      final response = await _httpClient.patch(
        Uri.parse('$_baseUrl/salary-configs/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(config.toJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update salary config');
      }
    } catch (e) {
      // Simulate update with mock
      final index = _mockConfigs.indexWhere((c) => c.id == id);
      if (index >= 0) {
        final updated = config.copyWith(
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }

  /// Delete salary config
  Future<void> deleteConfig(String id) async {
    try {
      final response = await _httpClient.delete(
        Uri.parse('$_baseUrl/salary-configs/$id'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete salary config');
      }
    } catch (e) {
      // Simulate delete with mock
      _mockConfigs.removeWhere((c) => c.id == id);
      return Future.delayed(const Duration(milliseconds: 300));
    }
  }

  /// Toggle config active status
  Future<SalaryConfig> toggleConfigStatus(String id, bool isActive) async {
    try {
      final response = await _httpClient.patch(
        Uri.parse('$_baseUrl/salary-configs/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isActive': isActive}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update status');
      }
    } catch (e) {
      // Simulate toggle with mock
      final index = _mockConfigs.indexWhere((c) => c.id == id);
      if (index >= 0) {
        final updated = _mockConfigs[index].copyWith(
          isActive: isActive,
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }

  /// Add allowance to config
  Future<SalaryConfig> addAllowance(
    String configId,
    Allowance allowance,
  ) async {
    try {
      final response = await _httpClient.post(
        Uri.parse('$_baseUrl/salary-configs/$configId/allowances'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(allowance.toJson()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to add allowance');
      }
    } catch (e) {
      // Simulate with mock
      final index = _mockConfigs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        final updated = _mockConfigs[index].copyWith(
          allowances: [..._mockConfigs[index].allowances, allowance],
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }

  /// Remove allowance from config
  Future<SalaryConfig> removeAllowance(
      String configId, String allowanceId) async {
    try {
      final response = await _httpClient.delete(
        Uri.parse('$_baseUrl/salary-configs/$configId/allowances/$allowanceId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to remove allowance');
      }
    } catch (e) {
      // Simulate with mock
      final index = _mockConfigs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        final updated = _mockConfigs[index].copyWith(
          allowances: _mockConfigs[index]
              .allowances
              .where((a) => a.id != allowanceId)
              .toList(),
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }

  /// Add deduction to config
  Future<SalaryConfig> addDeduction(
    String configId,
    Deduction deduction,
  ) async {
    try {
      final response = await _httpClient.post(
        Uri.parse('$_baseUrl/salary-configs/$configId/deductions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(deduction.toJson()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to add deduction');
      }
    } catch (e) {
      // Simulate with mock
      final index = _mockConfigs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        final updated = _mockConfigs[index].copyWith(
          deductions: [..._mockConfigs[index].deductions, deduction],
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }

  /// Remove deduction from config
  Future<SalaryConfig> removeDeduction(
      String configId, String deductionId) async {
    try {
      final response = await _httpClient.delete(
        Uri.parse('$_baseUrl/salary-configs/$configId/deductions/$deductionId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SalaryConfig.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to remove deduction');
      }
    } catch (e) {
      // Simulate with mock
      final index = _mockConfigs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        final updated = _mockConfigs[index].copyWith(
          deductions: _mockConfigs[index]
              .deductions
              .where((d) => d.id != deductionId)
              .toList(),
          updatedAt: DateTime.now(),
        );
        _mockConfigs[index] = updated;
        return Future.delayed(
          const Duration(milliseconds: 300),
          () => updated,
        );
      }
      throw Exception('Config not found');
    }
  }
}
