// lib/screens/cash/cash_model.dart
class CashShift {
  final int id;
  final DateTime openTime;
  final DateTime? closeTime;
  final double openingBalance;
  final double? closingBalance;
  final bool isOpen;
  final int userId;

  CashShift({
    required this.id,
    required this.openTime,
    this.closeTime,
    required this.openingBalance,
    this.closingBalance,
    required this.isOpen,
    required this.userId,
  });
}

class CashTransaction {
  final int id;
  final DateTime dateTime;
  final String type; // 'income' (thu), 'expense' (chi)
  final String category; // 'payment', 'change', 'withdraw', 'deposit'
  final double amount;
  final String? billId;
  final String? customerName;
  final String? note;
  final int shiftId;
  final int createdBy;

  CashTransaction({
    required this.id,
    required this.dateTime,
    required this.type,
    required this.category,
    required this.amount,
    this.billId,
    this.customerName,
    this.note,
    required this.shiftId,
    required this.createdBy,
  });
}

class CashSummary {
  final CashShift? currentShift;
  final double currentBalance;
  final double totalIncome;
  final double totalExpense;
  final List<CashTransaction> todayTransactions;

  CashSummary({
    this.currentShift,
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.todayTransactions,
  });
}
