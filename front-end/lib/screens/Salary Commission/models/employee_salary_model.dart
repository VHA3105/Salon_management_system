class EmployeeSalaryInfo {
  final String employeeId;
  final String employeeName;
  final String position;
  final String profileImage;
  final double baseSalary;
  final double commission;
  final double deduction;
  final double totalSalary;
  final int workDays;
  final int presentDays;
  final String paymentStatus; // 'Paid', 'Pending', 'Overdue'
  final DateTime lastPaymentDate;
  final DateTime nextPaymentDate;

  EmployeeSalaryInfo({
    required this.employeeId,
    required this.employeeName,
    required this.position,
    required this.profileImage,
    required this.baseSalary,
    required this.commission,
    required this.deduction,
    required this.totalSalary,
    required this.workDays,
    required this.presentDays,
    required this.paymentStatus,
    required this.lastPaymentDate,
    required this.nextPaymentDate,
  });
}

class SalaryBreakdown {
  final String employeeId;
  final DateTime month;
  final double baseSalary;
  final double allowance;
  final double bonus;
  final double commission;
  final double totalEarnings;
  final double insuranceDeduction;
  final double taxDeduction;
  final double otherDeduction;
  final double totalDeduction;
  final double netSalary;
  final String notes;

  SalaryBreakdown({
    required this.employeeId,
    required this.month,
    required this.baseSalary,
    required this.allowance,
    required this.bonus,
    required this.commission,
    required this.totalEarnings,
    required this.insuranceDeduction,
    required this.taxDeduction,
    required this.otherDeduction,
    required this.totalDeduction,
    required this.netSalary,
    required this.notes,
  });
}

class CommissionDetail {
  final String employeeId;
  final DateTime month;
  final double serviceRevenue;
  final double commissionRate;
  final double totalCommission;
  final List<CommissionItem> items;

  CommissionDetail({
    required this.employeeId,
    required this.month,
    required this.serviceRevenue,
    required this.commissionRate,
    required this.totalCommission,
    required this.items,
  });
}

class CommissionItem {
  final String serviceName;
  final int serviceCount;
  final double serviceValue;
  final double commissionAmount;

  CommissionItem({
    required this.serviceName,
    required this.serviceCount,
    required this.serviceValue,
    required this.commissionAmount,
  });
}
