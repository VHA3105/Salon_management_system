// lib/screens/cash/cash_provider.dart
import 'package:flutter/material.dart';
import 'cash_model.dart';

class CashProvider extends ChangeNotifier {
  CashSummary? _cashSummary;

  CashSummary? get cashSummary => _cashSummary;

  // Khởi tạo dữ liệu mẫu
  void initializeSampleData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Tạo ca làm việc mẫu
    final shift = CashShift(
      id: 1,
      openTime: today.add(const Duration(hours: 8)), // 8:00 AM
      openingBalance: 5000000,
      isOpen: true,
      userId: 1,
    );

    // Tạo giao dịch mẫu
    final transactions = [
      CashTransaction(
        id: 1,
        dateTime: today.add(const Duration(hours: 9, minutes: 30)),
        type: 'income',
        category: 'payment',
        amount: 750000,
        billId: 'HD001',
        customerName: 'Nguyễn Văn A',
        note: 'Thanh toán dịch vụ spa',
        shiftId: 1,
        createdBy: 1,
      ),
      CashTransaction(
        id: 2,
        dateTime: today.add(const Duration(hours: 10, minutes: 15)),
        type: 'expense',
        category: 'change',
        amount: 50000,
        customerName: 'Trần Thị B',
        note: 'Thối tiền',
        shiftId: 1,
        createdBy: 1,
      ),
      CashTransaction(
        id: 3,
        dateTime: today.add(const Duration(hours: 11, minutes: 0)),
        type: 'income',
        category: 'payment',
        amount: 1200000,
        billId: 'HD002',
        customerName: 'Lê Văn C',
        note: 'Thanh toán gói chăm sóc da',
        shiftId: 1,
        createdBy: 1,
      ),
      CashTransaction(
        id: 4,
        dateTime: today.add(const Duration(hours: 14, minutes: 30)),
        type: 'expense',
        category: 'withdraw',
        amount: 1000000,
        note: 'Rút tiền chi phí',
        shiftId: 1,
        createdBy: 1,
      ),
    ];

    // Tính tổng thu, tổng chi
    final totalIncome = transactions
        .where((t) => t.type == 'income')
        .fold<double>(0, (sum, t) => sum + t.amount);

    final totalExpense = transactions
        .where((t) => t.type == 'expense')
        .fold<double>(0, (sum, t) => sum + t.amount);

    // Số dư hiện tại = tiền mở ca + tổng thu - tổng chi
    final currentBalance = shift.openingBalance + totalIncome - totalExpense;

    _cashSummary = CashSummary(
      currentShift: shift,
      currentBalance: currentBalance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      todayTransactions: transactions,
    );

    notifyListeners();
  }

  // Mở ca
  void openShift(double openingBalance) {
    final now = DateTime.now();

    final shift = CashShift(
      id: 1,
      openTime: now,
      openingBalance: openingBalance,
      isOpen: true,
      userId: 1,
    );

    _cashSummary = CashSummary(
      currentShift: shift,
      currentBalance: openingBalance,
      totalIncome: 0,
      totalExpense: 0,
      todayTransactions: [],
    );

    notifyListeners();

    // Hiển thị thông báo
    _showSnackBar('Mở ca thành công');
  }

  // Đóng ca
  void closeShift(double closingBalance) {
    if (_cashSummary == null || _cashSummary!.currentShift == null) return;

    final shift = _cashSummary!.currentShift!;
    final closedShift = CashShift(
      id: shift.id,
      openTime: shift.openTime,
      closeTime: DateTime.now(),
      openingBalance: shift.openingBalance,
      closingBalance: closingBalance,
      isOpen: false,
      userId: shift.userId,
    );

    _cashSummary = CashSummary(
      currentShift: closedShift,
      currentBalance: closingBalance,
      totalIncome: _cashSummary!.totalIncome,
      totalExpense: _cashSummary!.totalExpense,
      todayTransactions: _cashSummary!.todayTransactions,
    );

    notifyListeners();

    // Hiển thị thông báo
    _showSnackBar('Đóng ca thành công');
  }

  // Thêm giao dịch
  void addTransaction({
    required String type,
    required String category,
    required double amount,
    String? billId,
    String? customerName,
    String? note,
  }) {
    if (_cashSummary == null || _cashSummary!.currentShift == null) {
      _showSnackBar('Vui lòng mở ca trước');
      return;
    }

    final newTransaction = CashTransaction(
      id: DateTime.now().millisecondsSinceEpoch,
      dateTime: DateTime.now(),
      type: type,
      category: category,
      amount: amount,
      billId: billId,
      customerName: customerName,
      note: note,
      shiftId: _cashSummary!.currentShift!.id,
      createdBy: 1,
    );

    // Cập nhật danh sách giao dịch
    final updatedTransactions = [
      ..._cashSummary!.todayTransactions,
      newTransaction
    ];

    // Tính lại tổng thu/chi và số dư
    double totalIncome = 0;
    double totalExpense = 0;

    for (var t in updatedTransactions) {
      if (t.type == 'income') {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    final currentBalance =
        _cashSummary!.currentShift!.openingBalance + totalIncome - totalExpense;

    _cashSummary = CashSummary(
      currentShift: _cashSummary!.currentShift,
      currentBalance: currentBalance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      todayTransactions: updatedTransactions,
    );

    notifyListeners();

    // Hiển thị thông báo
    _showSnackBar('Thêm giao dịch thành công');
  }

  void _showSnackBar(String message) {
    // Cần có BuildContext, sẽ xử lý trong màn hình
  }
}
