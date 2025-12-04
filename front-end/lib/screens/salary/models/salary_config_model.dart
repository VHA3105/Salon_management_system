import 'package:flutter/foundation.dart';

/// Employee group (Nhóm nhân viên)
enum EmployeeGroup {
  receptionist, // Lễ tân
  technician, // Kỹ thuật viên
  manager, // Quản lý
  other; // Khác

  String get label {
    switch (this) {
      case EmployeeGroup.receptionist:
        return 'Lễ tân';
      case EmployeeGroup.technician:
        return 'Kỹ thuật viên';
      case EmployeeGroup.manager:
        return 'Quản lý';
      case EmployeeGroup.other:
        return 'Khác';
    }
  }

  static EmployeeGroup fromString(String? value) {
    switch (value) {
      case 'receptionist':
        return EmployeeGroup.receptionist;
      case 'technician':
        return EmployeeGroup.technician;
      case 'manager':
        return EmployeeGroup.manager;
      default:
        return EmployeeGroup.other;
    }
  }
}

/// Commission rate for a service (Hoa hồng theo dịch vụ)
class CommissionRate {
  final String serviceId;
  final String serviceName;
  final double rate; // Tỉ lệ hoa hồng (%)

  CommissionRate({
    required this.serviceId,
    required this.serviceName,
    required this.rate,
  });

  CommissionRate copyWith({
    String? serviceId,
    String? serviceName,
    double? rate,
  }) {
    return CommissionRate(
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      rate: rate ?? this.rate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'serviceName': serviceName,
      'rate': rate,
    };
  }

  factory CommissionRate.fromJson(Map<String, dynamic> json) {
    return CommissionRate(
      serviceId: json['serviceId'] ?? '',
      serviceName: json['serviceName'] ?? '',
      rate: (json['rate'] ?? 0.0).toDouble(),
    );
  }
}

/// Allowance item (Phụ cấp: ăn, chuyên môn, ca tối…)
class Allowance {
  final String id;
  final String name; // Tên phụ cấp (ăn, chuyên môn, ca tối)
  final double amount; // Số tiền phụ cấp
  final String? description;

  Allowance({
    required this.id,
    required this.name,
    required this.amount,
    this.description,
  });

  Allowance copyWith({
    String? id,
    String? name,
    double? amount,
    String? description,
  }) {
    return Allowance(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'description': description,
    };
  }

  factory Allowance.fromJson(Map<String, dynamic> json) {
    return Allowance(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      description: json['description'],
    );
  }
}

/// Deduction item (Giảm trừ: phạt, nghỉ không phép)
class Deduction {
  final String id;
  final String name; // Tên giảm trừ (phạt, nghỉ không phép)
  final double amount; // Số tiền giảm trừ
  final String? description;

  Deduction({
    required this.id,
    required this.name,
    required this.amount,
    this.description,
  });

  Deduction copyWith({
    String? id,
    String? name,
    double? amount,
    String? description,
  }) {
    return Deduction(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'description': description,
    };
  }

  factory Deduction.fromJson(Map<String, dynamic> json) {
    return Deduction(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      description: json['description'],
    );
  }
}

/// Salary configuration for an employee group
class SalaryConfig {
  final String id;
  final EmployeeGroup group; // Nhóm nhân viên
  final double baseSalaryPerHour; // Lương cứng (tính theo giờ)
  final List<CommissionRate> commissionRates; // Hoa hồng theo dịch vụ
  final List<Allowance> allowances; // Phụ cấp
  final List<Deduction> deductions; // Giảm trừ
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  SalaryConfig({
    required this.id,
    required this.group,
    required this.baseSalaryPerHour,
    this.commissionRates = const [],
    this.allowances = const [],
    this.deductions = const [],
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  SalaryConfig copyWith({
    String? id,
    EmployeeGroup? group,
    double? baseSalaryPerHour,
    List<CommissionRate>? commissionRates,
    List<Allowance>? allowances,
    List<Deduction>? deductions,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return SalaryConfig(
      id: id ?? this.id,
      group: group ?? this.group,
      baseSalaryPerHour: baseSalaryPerHour ?? this.baseSalaryPerHour,
      commissionRates: commissionRates ?? this.commissionRates,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  // Calculate total allowances
  double getTotalAllowances() {
    return allowances.fold(0, (sum, a) => sum + a.amount);
  }

  // Calculate total deductions
  double getTotalDeductions() {
    return deductions.fold(0, (sum, d) => sum + d.amount);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group': group.name,
      'baseSalaryPerHour': baseSalaryPerHour,
      'commissionRates': commissionRates.map((c) => c.toJson()).toList(),
      'allowances': allowances.map((a) => a.toJson()).toList(),
      'deductions': deductions.map((d) => d.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory SalaryConfig.fromJson(Map<String, dynamic> json) {
    return SalaryConfig(
      id: json['id'] ?? '',
      group: EmployeeGroup.fromString(json['group']),
      baseSalaryPerHour: (json['baseSalaryPerHour'] ?? 0.0).toDouble(),
      commissionRates: (json['commissionRates'] as List?)
              ?.map((e) => CommissionRate.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      allowances: (json['allowances'] as List?)
              ?.map((e) => Allowance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      deductions: (json['deductions'] as List?)
              ?.map((e) => Deduction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      isActive: json['isActive'] ?? true,
    );
  }
}
