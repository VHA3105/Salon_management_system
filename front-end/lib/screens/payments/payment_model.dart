enum PaymentMethod {
  CASH,
  BANK_TRANSFER,
  CREDIT_CARD,
  E_WALLET,
}

class Payment {
  final int id;
  final int billId;
  final double total;
  final PaymentMethod method;
  final bool isRefund;
  final DateTime? createdAt;

  Payment({
    required this.id,
    required this.billId,
    required this.total,
    required this.method,
    required this.isRefund,
    this.createdAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      billId: json['billId'],
      total: (json['total'] as num).toDouble(),
      method: PaymentMethod.values.firstWhere(
        (e) => e.toString().split('.').last == json['method'],
        orElse: () => PaymentMethod.CASH,
      ),
      isRefund: json['isRefund'] ?? false,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'total': total,
      'method': method.toString().split('.').last,
      'isRefund': isRefund,
    };
  }
}

class CreatePaymentDto {
  final int billId;
  final double total;
  final PaymentMethod method;
  final bool isRefund;

  CreatePaymentDto({
    required this.billId,
    required this.total,
    required this.method,
    this.isRefund = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'total': total,
      'method': method.toString().split('.').last,
      'isRefund': isRefund,
    };
  }
}
