import 'package:flutter/foundation.dart';
import '../screens/inventory/models/stock_receipt.dart';

class InventoryService {
  InventoryService._privateConstructor();
  static final InventoryService instance =
      InventoryService._privateConstructor();

  final List<StockReceipt> _receipts = [];
  int _nextId = 1;

  List<StockReceipt> getReceipts() => List.unmodifiable(_receipts);

  StockReceipt addReceipt({
    required int productId,
    required int importQuantity,
    required DateTime dateEntry,
    required double priceOriginal,
    required DateTime exDate,
    String? note,
    ReceiptType receiptType = ReceiptType.newImport,
    int? originalReceiptId,
  }) {
    final receipt = StockReceipt(
      id: _nextId++,
      productId: productId,
      importQuantity: importQuantity,
      dateEntry: dateEntry,
      priceOriginal: priceOriginal,
      exDate: exDate,
      note: note,
      receiptType: receiptType,
      originalReceiptId: originalReceiptId,
    );
    _receipts.add(receipt);
    if (kDebugMode) {
      // ignore: avoid_print
      print(
          'InventoryService: added receipt id=${receipt.id} type=${receipt.receiptType}');
    }
    return receipt;
  }

  void clear() {
    _receipts.clear();
    _nextId = 1;
  }
}
