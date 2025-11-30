class CashDrawer {
  final int shiftId;
  final bool isOpen;
  final double? firstShift;
  final double? lastReal;
  final double currentBalance;
  final double totalIncome;
  final double totalExpense;
  final List<dynamic> transactions; // List transaction từ BE, giữ dynamic tạm

  CashDrawer({
    required this.shiftId,
    required this.isOpen,
    this.firstShift,
    this.lastReal,
    required this.currentBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.transactions,
  });

  factory CashDrawer.fromJson(Map<String, dynamic> json) {
    return CashDrawer(
      shiftId: json['shiftId'],
      isOpen: json['isOpen'] ?? false,
      firstShift: json['firstShift']?.toDouble(),
      lastReal: json['lastReal']?.toDouble(),
      currentBalance: (json['currentBalance'] ?? 0).toDouble(),
      totalIncome: (json['totalIncome'] ?? 0).toDouble(),
      totalExpense: (json['totalExpense'] ?? 0).toDouble(),
      transactions: json['transactions'] ?? [],
    );
  }
}
