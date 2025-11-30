enum ItemType {
  PRODUCT,
  SERVICE,
  PLAN,
}

class BillDetail {
  final int id;
  final int billId;
  final int itemId;
  final ItemType typeItem;
  final double price;
  final double discountPercent;
  final int quantity;

  BillDetail({
    required this.id,
    required this.billId,
    required this.itemId,
    required this.typeItem,
    required this.price,
    required this.discountPercent,
    required this.quantity,
  });

  factory BillDetail.fromJson(Map<String, dynamic> json) {
    return BillDetail(
      id: json['id'],
      billId: json['billId'],
      itemId: json['itemId'],
      typeItem: ItemType.values.firstWhere(
        (e) => e.toString().split('.').last == json['typeItem'],
        orElse: () => ItemType.SERVICE,
      ),
      price: (json['price'] as num).toDouble(),
      discountPercent: (json['discountPercent'] as num).toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  double get finalPrice {
    return price * (1 - discountPercent / 100);
  }
}

class Bill {
  final int id;
  final int userId;
  final int? customerId;
  final String? nameUser;
  final double totalValue;
  final double totalPayment;
  final String status;
  final DateTime dateEst;
  final List<BillDetail> details;

  Bill({
    required this.id,
    required this.userId,
    this.customerId,
    this.nameUser,
    required this.totalValue,
    required this.totalPayment,
    required this.status,
    required this.dateEst,
    required this.details,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      userId: json['userId'],
      customerId: json['customerId'],
      nameUser: json['nameUser'],
      totalValue: (json['totalValue'] as num).toDouble(),
      totalPayment: (json['totalPayment'] as num).toDouble(),
      status: json['status'],
      dateEst: DateTime.parse(json['dateEst']),
      details: (json['details'] as List)
          .map((detail) => BillDetail.fromJson(detail))
          .toList(),
    );
  }

  bool get isPaid => status == 'PAID';
  bool get isCanceled => status == 'CANCELED';
  double get remainingAmount => totalValue - totalPayment;
}

class CreateBillDetailDto {
  final int itemId;
  final ItemType typeItem;
  final double price;
  final double discountPercent;

  CreateBillDetailDto({
    required this.itemId,
    required this.typeItem,
    required this.price,
    this.discountPercent = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'typeItem': typeItem.toString().split('.').last,
      'price': price,
      'discountPercent': discountPercent,
    };
  }
}

class CreateBillDto {
  final int userId;
  final int? customerId;
  final String? nameUser;
  final double totalPayment;
  final List<CreateBillDetailDto> details;

  CreateBillDto({
    required this.userId,
    this.customerId,
    this.nameUser,
    required this.totalPayment,
    required this.details,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'customerId': customerId,
      'nameUser': nameUser,
      'totalPayment': totalPayment,
      'details': details.map((detail) => detail.toJson()).toList(),
    };
  }
}
