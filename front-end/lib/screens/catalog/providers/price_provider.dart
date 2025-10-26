import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/price_model.dart';

class PriceProvider extends ChangeNotifier {
  final List<Price> _prices = [];

  List<Price> get prices => List.unmodifiable(_prices);

  void addPrice(Price price) {
    _prices.add(price);
    notifyListeners();
  }

  void updatePrice(String id, Price updated) {
    final index = _prices.indexWhere((p) => p.id == id);
    if (index != -1) {
      _prices[index] = updated;
      notifyListeners();
    }
  }

  void deletePrice(String id) {
    _prices.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Price? getById(String id) {
    return _prices.firstWhere((p) => p.id == id,
        orElse: () => Price(
              id: '',
              name: 'Không tìm thấy',
              amount: 0,
            ));
  }
}
