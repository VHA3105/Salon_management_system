class StockReceipt {
  final int id;
  final int productId;
  final int importQuantity;
  final DateTime dateEntry;
  final double priceOriginal;
  final DateTime exDate;
  final Product? product;
  final int? daysRemaining;
  final String? note;
  final ReceiptType receiptType;
  final int? originalReceiptId;

  StockReceipt({
    required this.id,
    required this.productId,
    required this.importQuantity,
    required this.dateEntry,
    required this.priceOriginal,
    required this.exDate,
    this.product,
    this.daysRemaining,
    this.note,
    this.receiptType = ReceiptType.newImport,
    this.originalReceiptId,
  });

  factory StockReceipt.fromJson(Map<String, dynamic> json) {
    return StockReceipt(
      id: json['id'],
      productId: json['productId'],
      importQuantity: json['importQuantity'],
      dateEntry: DateTime.parse(json['dateEntry']),
      priceOriginal: json['priceOriginal']?.toDouble() ?? 0.0,
      exDate: DateTime.parse(json['exDate']),
      product:
          json['product'] != null ? Product.fromJson(json['product']) : null,
      daysRemaining: json['daysRemaining'],
      note: json['note'],
      receiptType: ReceiptType.values.firstWhere(
        (e) => e.toString() == 'ReceiptType.${json['receiptType']}',
        orElse: () => ReceiptType.newImport,
      ),
      originalReceiptId: json['originalReceiptId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'importQuantity': importQuantity,
      'dateEntry': dateEntry.toIso8601String(),
      'priceOriginal': priceOriginal,
      'exDate': exDate.toIso8601String(),
      'note': note,
      'receiptType': receiptType.toString().split('.').last,
      'originalReceiptId': originalReceiptId,
    };
  }

  StockReceipt copyWith({
    int? productId,
    int? importQuantity,
    DateTime? dateEntry,
    double? priceOriginal,
    DateTime? exDate,
    String? note,
    ReceiptType? receiptType,
  }) {
    return StockReceipt(
      id: id,
      productId: productId ?? this.productId,
      importQuantity: importQuantity ?? this.importQuantity,
      dateEntry: dateEntry ?? this.dateEntry,
      priceOriginal: priceOriginal ?? this.priceOriginal,
      exDate: exDate ?? this.exDate,
      product: product,
      daysRemaining: daysRemaining,
      note: note ?? this.note,
      receiptType: receiptType ?? this.receiptType,
      originalReceiptId: originalReceiptId,
    );
  }
}

enum ReceiptType {
  newImport,
  additionalImport,
  correction,
  export,
}

class Product {
  final int id;
  final String name;
  final String code;
  final String? unit;
  final double? currentStock;

  Product({
    required this.id,
    required this.name,
    required this.code,
    this.unit,
    this.currentStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      unit: json['unit'],
      currentStock: json['currentStock']?.toDouble(),
    );
  }
}
