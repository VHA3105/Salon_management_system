import 'package:flutter/material.dart';
import '../models/salary_config_model.dart';
import '../services/salary_config_service.dart';

/// Salary Config Provider - Manages salary configuration state
class SalaryConfigProvider extends ChangeNotifier {
  final SalaryConfigService _service = SalaryConfigService();

  List<SalaryConfig> _configs = [];
  SalaryConfig? _currentConfig;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<SalaryConfig> get configs => _configs;
  SalaryConfig? get currentConfig => _currentConfig;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Initialize - load all configs
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _configs = await _service.getAllConfigs();
      if (_configs.isNotEmpty) {
        _currentConfig = _configs[0];
      }
    } catch (e) {
      _errorMessage = 'Lỗi tải cấu hình lương: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get config by employee group
  Future<SalaryConfig?> getConfigByGroup(EmployeeGroup group) async {
    try {
      return await _service.getConfigByGroup(group);
    } catch (e) {
      _errorMessage = 'Lỗi tải cấu hình: $e';
      notifyListeners();
      return null;
    }
  }

  /// Set current config
  void setCurrentConfig(SalaryConfig config) {
    _currentConfig = config;
    notifyListeners();
  }

  /// Create new salary config
  Future<void> createConfig(SalaryConfig config) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newConfig = await _service.createConfig(config);
      _configs.add(newConfig);
      _currentConfig = newConfig;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi tạo cấu hình: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update salary config
  Future<void> updateConfig(String id, SalaryConfig config) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.updateConfig(id, config);
      final index = _configs.indexWhere((c) => c.id == id);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == id) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi cập nhật cấu hình: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete salary config
  Future<void> deleteConfig(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteConfig(id);
      _configs.removeWhere((c) => c.id == id);
      if (_currentConfig?.id == id) {
        _currentConfig = _configs.isNotEmpty ? _configs[0] : null;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi xóa cấu hình: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle config active status
  Future<void> toggleConfigStatus(String id, bool isActive) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.toggleConfigStatus(id, isActive);
      final index = _configs.indexWhere((c) => c.id == id);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == id) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi cập nhật trạng thái: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add allowance to config
  Future<void> addAllowance(String configId, Allowance allowance) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.addAllowance(configId, allowance);
      final index = _configs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == configId) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi thêm phụ cấp: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Remove allowance from config
  Future<void> removeAllowance(String configId, String allowanceId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.removeAllowance(configId, allowanceId);
      final index = _configs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == configId) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi xóa phụ cấp: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add deduction to config
  Future<void> addDeduction(String configId, Deduction deduction) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.addDeduction(configId, deduction);
      final index = _configs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == configId) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi thêm giảm trừ: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Remove deduction from config
  Future<void> removeDeduction(String configId, String deductionId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _service.removeDeduction(configId, deductionId);
      final index = _configs.indexWhere((c) => c.id == configId);
      if (index >= 0) {
        _configs[index] = updated;
      }
      if (_currentConfig?.id == configId) {
        _currentConfig = updated;
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Lỗi xóa giảm trừ: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get config by group
  SalaryConfig? getConfigForGroup(EmployeeGroup group) {
    try {
      return _configs.firstWhere((c) => c.group == group);
    } catch (e) {
      return null;
    }
  }

  /// Get all active configs
  List<SalaryConfig> getActiveConfigs() {
    return _configs.where((c) => c.isActive).toList();
  }

  /// Get configs by group
  List<SalaryConfig> getConfigsByGroup(EmployeeGroup group) {
    return _configs.where((c) => c.group == group).toList();
  }
}
