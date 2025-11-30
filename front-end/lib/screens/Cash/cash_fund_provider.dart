import 'package:flutter/material.dart';
import 'cash_fund_model.dart';
import 'cash_fund_service.dart';

class CashDrawerProvider extends ChangeNotifier {
  final CashDrawerService _service = CashDrawerService();

  CashDrawer? currentShift;
  bool isLoading = false;

  final int userId = 3; // đổi theo user thực tế

  Future<void> fetchCurrentShift() async {
    isLoading = true;
    notifyListeners();

    try {
      currentShift = await _service.getCurrentShift(userId);
    } catch (e) {
      print("Error fetchCurrentShift: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> openShift(double firstShift) async {
    final success = await _service.openShift(userId, firstShift);
    if (success) await fetchCurrentShift();
    return success;
  }

  Future<bool> closeShift(double lastReal) async {
    final success = await _service.closeShift(userId, lastReal);
    if (success) await fetchCurrentShift();
    return success;
  }
}
