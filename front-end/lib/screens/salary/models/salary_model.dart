/// Service Revenue breakdown for detailed view
class ServiceRevenue {
  final String serviceId;
  final String serviceName;
  final double revenue;
  final double commission;

  const ServiceRevenue({
    required this.serviceId,
    required this.serviceName,
    required this.revenue,
    required this.commission,
  });

  factory ServiceRevenue.fromJson(Map<String, dynamic> json) {
    return ServiceRevenue(
      serviceId: json['serviceId'] as String,
      serviceName: json['serviceName'] as String,
      revenue: (json['revenue'] as num).toDouble(),
      commission: (json['commission'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'serviceName': serviceName,
        'revenue': revenue,
        'commission': commission,
      };
}

/// Payroll Status for finalization workflow
enum PayrollStatus {
  draft('Bản nháp'),
  processing('Đang xử lý'),
  finalized('Đã chốt'),
  locked('Khoá');

  final String label;
  const PayrollStatus(this.label);
}

/// Salary Model - Represents employee salary information with admin features
class SalaryRecord {
  final String id;
  final String employeeName;
  final String employeeId;
  final String role;
  final String avatar;
  final String? department;

  // Base salary components
  final double baseSalary;
  final double commission;
  final double bonus;
  final double allowance; // Ăn, chuyên môn, ca tối, etc.
  final double deduction; // Cũ "deduction" - giữ lại để compatible
  final double penalty; // Phạt đi trễ, nghỉ không phép

  // Work information
  final int workDays;
  final int totalDays;
  final double workHours; // Tổng giờ công
  final List<String> shifts; // Ca làm việc

  // KPI and details
  final double kpiBonus; // Thưởng KPI
  final double totalRevenue; // Tổng doanh thu
  final List<ServiceRevenue>
      serviceBreakdown; // Chi tiết doanh thu từng dịch vụ

  // Salary management
  final double totalSalary;
  final SalaryStatus status; // Cũ - dùng cho payment status
  final PayrollStatus payrollStatus; // Mới - cho workflow finalization
  final DateTime month;
  final DateTime? paidDate;
  final DateTime? finalizedDate;
  final bool isLocked; // Khoá - không cho sửa sau khi chốt

  const SalaryRecord({
    required this.id,
    required this.employeeName,
    required this.employeeId,
    required this.role,
    required this.avatar,
    this.department,
    required this.baseSalary,
    required this.commission,
    required this.bonus,
    this.allowance = 0.0,
    required this.deduction,
    this.penalty = 0.0,
    required this.workDays,
    required this.totalDays,
    this.workHours = 0.0,
    this.shifts = const [],
    this.kpiBonus = 0.0,
    this.totalRevenue = 0.0,
    this.serviceBreakdown = const [],
    required this.totalSalary,
    required this.status,
    this.payrollStatus = PayrollStatus.draft,
    required this.month,
    this.paidDate,
    this.finalizedDate,
    this.isLocked = false,
  });

  /// Calculate effective salary rate based on work days
  double get effectiveRate => (workDays / totalDays).clamp(0.0, 1.0);

  /// Calculate adjusted salary based on work days
  double get adjustedSalary {
    final adjustedBase = baseSalary * effectiveRate;
    final adjustedCommission = commission * effectiveRate;
    return adjustedBase + adjustedCommission + bonus - deduction;
  }

  /// Copy with method for creating modified instances
  SalaryRecord copyWith({
    String? id,
    String? employeeName,
    String? employeeId,
    String? role,
    String? avatar,
    String? department,
    double? baseSalary,
    double? commission,
    double? bonus,
    double? allowance,
    double? deduction,
    double? penalty,
    int? workDays,
    int? totalDays,
    double? workHours,
    List<String>? shifts,
    double? kpiBonus,
    double? totalRevenue,
    List<ServiceRevenue>? serviceBreakdown,
    double? totalSalary,
    SalaryStatus? status,
    PayrollStatus? payrollStatus,
    DateTime? month,
    DateTime? paidDate,
    DateTime? finalizedDate,
    bool? isLocked,
  }) {
    return SalaryRecord(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      employeeId: employeeId ?? this.employeeId,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      department: department ?? this.department,
      baseSalary: baseSalary ?? this.baseSalary,
      commission: commission ?? this.commission,
      bonus: bonus ?? this.bonus,
      allowance: allowance ?? this.allowance,
      deduction: deduction ?? this.deduction,
      penalty: penalty ?? this.penalty,
      workDays: workDays ?? this.workDays,
      totalDays: totalDays ?? this.totalDays,
      workHours: workHours ?? this.workHours,
      shifts: shifts ?? this.shifts,
      kpiBonus: kpiBonus ?? this.kpiBonus,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      serviceBreakdown: serviceBreakdown ?? this.serviceBreakdown,
      totalSalary: totalSalary ?? this.totalSalary,
      status: status ?? this.status,
      payrollStatus: payrollStatus ?? this.payrollStatus,
      month: month ?? this.month,
      paidDate: paidDate ?? this.paidDate,
      finalizedDate: finalizedDate ?? this.finalizedDate,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeName': employeeName,
        'employeeId': employeeId,
        'role': role,
        'avatar': avatar,
        'department': department,
        'baseSalary': baseSalary,
        'commission': commission,
        'bonus': bonus,
        'allowance': allowance,
        'deduction': deduction,
        'penalty': penalty,
        'totalSalary': totalSalary,
        'workDays': workDays,
        'totalDays': totalDays,
        'workHours': workHours,
        'shifts': shifts,
        'kpiBonus': kpiBonus,
        'totalRevenue': totalRevenue,
        'serviceBreakdown': serviceBreakdown.map((s) => s.toJson()).toList(),
        'status': status.toString().split('.').last,
        'payrollStatus': payrollStatus.toString().split('.').last,
        'isLocked': isLocked,
        'month': month.toIso8601String(),
        'paidDate': paidDate?.toIso8601String(),
        'finalizedDate': finalizedDate?.toIso8601String(),
      };

  /// Create from JSON
  factory SalaryRecord.fromJson(Map<String, dynamic> json) {
    return SalaryRecord(
      id: json['id'] as String,
      employeeName: json['employeeName'] as String,
      employeeId: json['employeeId'] as String,
      role: json['role'] as String,
      avatar: json['avatar'] as String,
      department: json['department'] as String?,
      baseSalary: (json['baseSalary'] as num).toDouble(),
      commission: (json['commission'] as num).toDouble(),
      bonus: (json['bonus'] as num).toDouble(),
      allowance: json['allowance'] != null
          ? (json['allowance'] as num).toDouble()
          : 0.0,
      deduction: (json['deduction'] as num).toDouble(),
      penalty:
          json['penalty'] != null ? (json['penalty'] as num).toDouble() : 0.0,
      totalSalary: (json['totalSalary'] as num).toDouble(),
      workDays: json['workDays'] as int,
      totalDays: json['totalDays'] as int,
      workHours: json['workHours'] != null
          ? (json['workHours'] as num).toDouble()
          : 0.0,
      shifts: json['shifts'] != null
          ? List<String>.from(json['shifts'] as List<dynamic>)
          : [],
      kpiBonus:
          json['kpiBonus'] != null ? (json['kpiBonus'] as num).toDouble() : 0.0,
      totalRevenue: json['totalRevenue'] != null
          ? (json['totalRevenue'] as num).toDouble()
          : 0.0,
      serviceBreakdown: json['serviceBreakdown'] != null
          ? (json['serviceBreakdown'] as List<dynamic>)
              .map((e) => ServiceRevenue.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      status: json['status'] != null
          ? SalaryStatus.values.firstWhere(
              (e) => e.toString().split('.').last == json['status'],
              orElse: () => SalaryStatus.pending,
            )
          : SalaryStatus.pending,
      payrollStatus: json['payrollStatus'] != null
          ? PayrollStatus.values.firstWhere(
              (e) => e.toString().split('.').last == json['payrollStatus'],
              orElse: () => PayrollStatus.draft,
            )
          : PayrollStatus.draft,
      isLocked: json['isLocked'] == true,
      month: DateTime.parse(json['month'] as String),
      paidDate:
          json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      finalizedDate: json['finalizedDate'] != null
          ? DateTime.parse(json['finalizedDate'])
          : null,
    );
  }
}

/// Enum for salary payment status
enum SalaryStatus {
  pending('Chưa trả'),
  paid('Đã trả'),
  approved('Đã duyệt'),
  rejected('Từ chối');

  final String label;
  const SalaryStatus(this.label);
}

/// Salary Summary for month overview
class SalarySummary {
  final double totalPaid;
  final double totalPending;
  final double totalApproved;
  final int employeeCount;
  final DateTime month;

  const SalarySummary({
    required this.totalPaid,
    required this.totalPending,
    required this.totalApproved,
    required this.employeeCount,
    required this.month,
  });

  double get grandTotal => totalPaid + totalPending + totalApproved;

  factory SalarySummary.fromRecords(List<SalaryRecord> records) {
    final month = records.isNotEmpty ? records.first.month : DateTime.now();
    final totalPaid = records
        .where((r) => r.status == SalaryStatus.paid)
        .fold<double>(0, (sum, r) => sum + r.totalSalary);
    final totalPending = records
        .where((r) => r.status == SalaryStatus.pending)
        .fold<double>(0, (sum, r) => sum + r.totalSalary);
    final totalApproved = records
        .where((r) => r.status == SalaryStatus.approved)
        .fold<double>(0, (sum, r) => sum + r.totalSalary);

    return SalarySummary(
      totalPaid: totalPaid,
      totalPending: totalPending,
      totalApproved: totalApproved,
      employeeCount: records.length,
      month: month,
    );
  }
}
