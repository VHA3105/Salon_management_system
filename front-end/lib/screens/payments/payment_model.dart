enum PaymentMethod {
  CASH,
  BANK_TRANSFER,
  CREDIT_CARD,
  E_WALLET,
}

enum PaymentStatus { PENDING, COMPLETED, CANCELLED }

class Payment {
  final int id;
  final int billId;
  final double total;
  final PaymentMethod method;
  final bool isRefund;
  final PaymentStatus status;
  final String? note;
  final DateTime? createdAt;

  Payment({
    required this.id,
    required this.billId,
    required this.total,
    required this.method,
    required this.isRefund,
    this.status = PaymentStatus.COMPLETED,
    this.note,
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
      status: PaymentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => PaymentStatus.COMPLETED,
      ),
      note: json['note'],
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'billId': billId,
      'total': total,
      'method': method.toString().split('.').last,
      'isRefund': isRefund,
      'status': status.toString().split('.').last,
      'note': note,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Payment copyWith({
    int? id,
    int? billId,
    double? total,
    PaymentMethod? method,
    bool? isRefund,
    PaymentStatus? status,
    String? note,
    DateTime? createdAt,
  }) {
    return Payment(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      total: total ?? this.total,
      method: method ?? this.method,
      isRefund: isRefund ?? this.isRefund,
      status: status ?? this.status,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CreatePaymentDto {
  final int billId;
  final double total;
  final PaymentMethod method;
  final bool isRefund;
  final PaymentStatus status;
  final String? note;

  CreatePaymentDto({
    required this.billId,
    required this.total,
    required this.method,
    this.isRefund = false,
    this.status = PaymentStatus.COMPLETED,
    this.note,
  });

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'total': total,
      'method': method.toString().split('.').last,
      'isRefund': isRefund,
      'status': status.toString().split('.').last,
      'note': note,
    };
  }

  Payment toPayment({int id = 0, DateTime? createdAt}) {
    return Payment(
      id: id,
      billId: billId,
      total: total,
      method: method,
      isRefund: isRefund,
      status: status,
      note: note,
      createdAt: createdAt ?? DateTime.now(),
    );
  }
}

class MockPaymentService {
  static final List<Payment> _payments = [];
  static int _nextId = 1;

  // Lấy tất cả payments
  static List<Payment> getAllPayments() {
    return List.from(_payments);
  }

  static Payment createPayment(CreatePaymentDto dto) {
    final payment = dto.toPayment(
      id: _nextId++,
      createdAt: DateTime.now(),
    );
    _payments.add(payment);
    return payment;
  }

  static Payment? getPaymentById(int id) {
    try {
      return _payments.firstWhere((payment) => payment.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<Payment> getPaymentsByBillId(int billId) {
    return _payments.where((payment) => payment.billId == billId).toList();
  }

  static Payment? updatePayment(int id, Payment updatedPayment) {
    final index = _payments.indexWhere((payment) => payment.id == id);
    if (index != -1) {
      _payments[index] = updatedPayment;
      return updatedPayment;
    }
    return null;
  }

  // Xóa payment
  static bool deletePayment(int id) {
    final index = _payments.indexWhere((payment) => payment.id == id);
    if (index != -1) {
      _payments.removeAt(index);
      return true;
    }
    return false;
  }

  static void clear() {
    _payments.clear();
    _nextId = 1;
  }
}
