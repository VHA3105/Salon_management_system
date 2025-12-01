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

  double get finalPrice => price * (1 - discountPercent / 100);
}

// ViewModel cho UI - hỗ trợ tạo hóa đơn
class BillDetailItem {
  final int itemId;
  final ItemType typeItem;
  final double price;
  final double discountPercent;
  final int quantity;
  final String itemName;

  BillDetailItem({
    required this.itemId,
    required this.typeItem,
    required this.price,
    required this.discountPercent,
    required this.quantity,
    required this.itemName,
  });

  double get finalPrice => price * (1 - discountPercent / 100) * quantity;

  BillDetail toBillDetail({required int billId}) {
    return BillDetail(
      id: 0,
      billId: billId,
      itemId: itemId,
      typeItem: typeItem,
      price: price,
      discountPercent: discountPercent,
      quantity: quantity,
    );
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

  bool get isPaid => status == 'PAID';
  bool get isCanceled => status == 'CANCELED';
  double get remainingAmount => totalValue - totalPayment;

  // Factory method để tạo Bill từ BillDetailItem list
  factory Bill.fromBillDetailItems({
    required int id,
    required int userId,
    int? customerId,
    String? nameUser,
    required List<BillDetailItem> items,
    required String status,
    required DateTime dateEst,
  }) {
    final details = items.map((item) => item.toBillDetail(billId: id)).toList();

    final totalValue = items.fold(0.0, (sum, item) => sum + item.finalPrice);

    return Bill(
      id: id,
      userId: userId,
      customerId: customerId,
      nameUser: nameUser,
      totalValue: totalValue,
      totalPayment: 0.0, // Mặc định chưa thanh toán
      status: status,
      dateEst: dateEst,
      details: details,
    );
  }

  // Chuyển đổi sang Map (hữu ích cho API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'customerId': customerId,
      'nameUser': nameUser,
      'totalValue': totalValue,
      'totalPayment': totalPayment,
      'status': status,
      'dateEst': dateEst.toIso8601String(),
      'details': details
          .map((detail) => {
                'id': detail.id,
                'billId': detail.billId,
                'itemId': detail.itemId,
                'typeItem': detail.typeItem.toString(),
                'price': detail.price,
                'discountPercent': detail.discountPercent,
                'quantity': detail.quantity,
              })
          .toList(),
    };
  }
}
