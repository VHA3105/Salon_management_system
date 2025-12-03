/// Salary Model - Represents employee salary information
class SalaryRecord {
  final String id;
  final String employeeName;
  final String employeeId;
  final String role;
  final String avatar;
  final double baseSalary;
  final double commission;
  final double bonus;
  final double deduction;
  final double totalSalary;
  final int workDays;
  final int totalDays;
  final SalaryStatus status;
  final DateTime month;
  final DateTime? paidDate;

  const SalaryRecord({
    required this.id,
    required this.employeeName,
    required this.employeeId,
    required this.role,
    required this.avatar,
    required this.baseSalary,
    required this.commission,
    required this.bonus,
    required this.deduction,
    required this.totalSalary,
    required this.workDays,
    required this.totalDays,
    required this.status,
    required this.month,
    this.paidDate,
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
    double? baseSalary,
    double? commission,
    double? bonus,
    double? deduction,
    double? totalSalary,
    int? workDays,
    int? totalDays,
    SalaryStatus? status,
    DateTime? month,
    DateTime? paidDate,
  }) {
    return SalaryRecord(
      id: id ?? this.id,
      employeeName: employeeName ?? this.employeeName,
      employeeId: employeeId ?? this.employeeId,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      baseSalary: baseSalary ?? this.baseSalary,
      commission: commission ?? this.commission,
      bonus: bonus ?? this.bonus,
      deduction: deduction ?? this.deduction,
      totalSalary: totalSalary ?? this.totalSalary,
      workDays: workDays ?? this.workDays,
      totalDays: totalDays ?? this.totalDays,
      status: status ?? this.status,
      month: month ?? this.month,
      paidDate: paidDate ?? this.paidDate,
    );
  }

  /// Convert to JSON for API calls
  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeName': employeeName,
        'employeeId': employeeId,
        'role': role,
        'avatar': avatar,
        'baseSalary': baseSalary,
        'commission': commission,
        'bonus': bonus,
        'deduction': deduction,
        'totalSalary': totalSalary,
        'workDays': workDays,
        'totalDays': totalDays,
        'status': status.toString(),
        'month': month.toIso8601String(),
        'paidDate': paidDate?.toIso8601String(),
      };

  /// Create from JSON
  factory SalaryRecord.fromJson(Map<String, dynamic> json) {
    return SalaryRecord(
      id: json['id'] as String,
      employeeName: json['employeeName'] as String,
      employeeId: json['employeeId'] as String,
      role: json['role'] as String,
      avatar: json['avatar'] as String,
      baseSalary: (json['baseSalary'] as num).toDouble(),
      commission: (json['commission'] as num).toDouble(),
      bonus: (json['bonus'] as num).toDouble(),
      deduction: (json['deduction'] as num).toDouble(),
      totalSalary: (json['totalSalary'] as num).toDouble(),
      workDays: json['workDays'] as int,
      totalDays: json['totalDays'] as int,
      status: SalaryStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => SalaryStatus.pending,
      ),
      month: DateTime.parse(json['month'] as String),
      paidDate:
          json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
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
