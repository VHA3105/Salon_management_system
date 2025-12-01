// payment_service.dart
import './payment_model.dart';

class PaymentService {
  // Sử dụng mock data thay vì gọi API
  static bool _useMockData = true; // Bật/tắt mock data

  // Helper method để tạo mock payments
  static List<Payment> _createMockPayments(int billId) {
    return [
      // Payment(
      //   id: 1,
      //   billId: billId,
      //   total: 500000,
      //   method: PaymentMethod.CASH,
      //   isRefund: false,
      //   status: PaymentStatus.COMPLETED,
      //   note: 'Thanh toán lần 1',
      //   createdAt: DateTime.now().subtract(const Duration(days: 1)),
      // ),
      // Payment(
      //   id: 2,
      //   billId: billId,
      //   total: 300000,
      //   method: PaymentMethod.BANK_TRANSFER,
      //   isRefund: false,
      //   status: PaymentStatus.PENDING,
      //   note: 'Thanh toán lần 2 - Chờ',
      //   createdAt: DateTime.now(),
      // ),
    ];
  }

  // Tạo payment mới - Mock version
  static Future<Payment> createPayment(
      CreatePaymentDto createPaymentDto) async {
    // Giả lập delay network
    await Future.delayed(const Duration(milliseconds: 800));

    if (_useMockData) {
      // Tạo payment mới từ DTO
      final newPayment = Payment(
        id: DateTime.now().millisecondsSinceEpoch,
        billId: createPaymentDto.billId,
        total: createPaymentDto.total,
        method: createPaymentDto.method,
        isRefund: createPaymentDto.isRefund,
        status: createPaymentDto.status,
        note: createPaymentDto.note,
        createdAt: DateTime.now(),
      );

      print('✅ Mock Payment Created: ${newPayment.toJson()}');
      return newPayment;
    } else {
      // Code gọi API thật (giữ nguyên để sau này dùng)
      throw Exception(
          'API calls are disabled. Enable _useMockData = false to use real API.');
    }
  }

  // Lấy payment theo ID - Mock version
  static Future<Payment> getPaymentById(int paymentId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (_useMockData) {
      // Tạo mock payment
      final mockPayment = Payment(
        id: paymentId,
        billId: 1001,
        total: 500000,
        method: PaymentMethod.CASH,
        isRefund: false,
        status: PaymentStatus.COMPLETED,
        note: 'Mock payment for testing',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      );

      return mockPayment;
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Lấy tất cả payments theo bill ID - Mock version
  static Future<List<Payment>> getPaymentsByBill(int billId) async {
    // Giả lập delay network
    await Future.delayed(const Duration(milliseconds: 600));

    if (_useMockData) {
      // Trả về mock payments
      final mockPayments = _createMockPayments(billId);
      print(
          '📋 Mock Payments for bill $billId: ${mockPayments.length} payments');
      return mockPayments;
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Lấy tất cả payments - Mock version
  static Future<List<Payment>> getAllPayments({
    int? page,
    int? limit,
    String? sortBy,
    String? order = 'asc',
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    if (_useMockData) {
      // Tạo danh sách mock payments
      return [
        Payment(
          id: 1,
          billId: 1001,
          total: 1500000,
          method: PaymentMethod.CASH,
          isRefund: false,
          status: PaymentStatus.COMPLETED,
          note: 'Thanh toán đầy đủ',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        Payment(
          id: 2,
          billId: 1002,
          total: 800000,
          method: PaymentMethod.BANK_TRANSFER,
          isRefund: false,
          status: PaymentStatus.COMPLETED,
          note: 'Chuyển khoản ngân hàng',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Xóa payment - Mock version
  static Future<void> deletePayment(int paymentId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (_useMockData) {
      print('🗑️ Mock Payment Deleted: $paymentId');
      return;
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Lấy payments theo khoảng thời gian - Mock version
  static Future<List<Payment>> getPaymentsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (_useMockData) {
      return [
        Payment(
          id: 1,
          billId: 1001,
          total: 1500000,
          method: PaymentMethod.CASH,
          isRefund: false,
          status: PaymentStatus.COMPLETED,
          note: 'Payment within date range',
          createdAt: startDate.add(const Duration(hours: 12)),
        ),
      ];
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Lấy thống kê payments - Mock version
  static Future<Map<String, dynamic>> getPaymentStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (_useMockData) {
      return {
        'totalPayments': 15,
        'totalRevenue': 12500000,
        'cashPayments': 8,
        'cardPayments': 4,
        'transferPayments': 3,
        'averagePayment': 833333,
        'pendingPayments': 2,
      };
    } else {
      throw Exception('API calls are disabled.');
    }
  }

  // Phương thức để bật/tắt mock data (nếu cần)
  static void enableMockData(bool enable) {
    _useMockData = enable;
  }

  // Phương thức để thêm mock payment cho testing
  static void addMockPayment(Payment payment) {
    // Có thể implement nếu cần quản lý mock data
  }
}

// Custom Exception class (giữ nguyên)
class HttpException implements Exception {
  final String message;
  final int? statusCode;

  HttpException(this.message, {this.statusCode});

  @override
  String toString() {
    return statusCode != null
        ? 'HttpException[$statusCode]: $message'
        : 'HttpException: $message';
  }
}
