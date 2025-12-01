import './bill_model.dart';

class BillService {
  static final List<Bill> _mockBills = [
    Bill(
      id: 1,
      userId: 1,
      customerId: 101,
      nameUser: 'Nguyễn Văn A',
      totalValue: 500000,
      totalPayment: 500000,
      status: 'PAID',
      dateEst: DateTime(2024, 1, 15),
      details: [
        BillDetail(
          id: 1,
          billId: 1,
          itemId: 1,
          typeItem: ItemType.PRODUCT,
          price: 200000,
          discountPercent: 0,
          quantity: 1,
        ),
        BillDetail(
          id: 2,
          billId: 1,
          itemId: 2,
          typeItem: ItemType.SERVICE,
          price: 300000,
          discountPercent: 10,
          quantity: 1,
        ),
      ],
    ),
    Bill(
      id: 2,
      userId: 1,
      customerId: 102,
      nameUser: 'Trần Thị B',
      totalValue: 750000,
      totalPayment: 500000,
      status: 'PENDING',
      dateEst: DateTime(2024, 1, 16),
      details: [
        BillDetail(
          id: 3,
          billId: 2,
          itemId: 3,
          typeItem: ItemType.SERVICE,
          price: 500000,
          discountPercent: 0,
          quantity: 1,
        ),
        BillDetail(
          id: 4,
          billId: 2,
          itemId: 4,
          typeItem: ItemType.PLAN,
          price: 250000,
          discountPercent: 0,
          quantity: 1,
        ),
      ],
    ),
    Bill(
      id: 3,
      userId: 2,
      customerId: 103,
      nameUser: 'Lê Văn C',
      totalValue: 300000,
      totalPayment: 0,
      status: 'CANCELED',
      dateEst: DateTime(2024, 1, 17),
      details: [
        BillDetail(
          id: 5,
          billId: 3,
          itemId: 5,
          typeItem: ItemType.PRODUCT,
          price: 300000,
          discountPercent: 5,
          quantity: 2,
        ),
      ],
    ),
  ];

  static int _nextBillId = 4;
  static int _nextBillDetailId = 6;

  static Future<Bill> createBill(createBillDto) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Tạo bill mới từ DTO
    final newBill = Bill(
      id: _nextBillId++,
      userId: createBillDto.userId,
      customerId: createBillDto.customerId,
      nameUser: createBillDto.nameUser,
      totalValue: createBillDto.totalValue,
      totalPayment: createBillDto.totalPayment,
      status: 'PENDING', // Mặc định khi tạo mới
      dateEst: createBillDto.dateEst,
      details: createBillDto.details.map((detailDto) {
        return BillDetail(
          id: _nextBillDetailId++,
          billId: _nextBillId - 1, // ID của bill vừa tạo
          itemId: detailDto.itemId,
          typeItem: detailDto.typeItem,
          price: detailDto.price,
          discountPercent: detailDto.discountPercent,
          quantity: detailDto.quantity,
        );
      }).toList(),
    );

    _mockBills.add(newBill);
    return newBill;
  }

  static Future<List<Bill>> getAllBills() async {
    // Giả lập độ trễ mạng
    await Future.delayed(const Duration(milliseconds: 300));

    // Trả về bản sao để tránh thay đổi trực tiếp
    return List<Bill>.from(_mockBills);
  }

  static Future<Bill> getBillById(int billId) async {
    // Giả lập độ trễ mạng
    await Future.delayed(const Duration(milliseconds: 200));

    final bill = _mockBills.firstWhere(
      (bill) => bill.id == billId,
      orElse: () => throw Exception('Bill not found with ID: $billId'),
    );

    return bill;
  }

  static Future<Bill> cancelBill(int billId) async {
    // Giả lập độ trễ mạng
    await Future.delayed(const Duration(milliseconds: 400));

    final billIndex = _mockBills.indexWhere((bill) => bill.id == billId);

    if (billIndex == -1) {
      throw Exception('Bill not found with ID: $billId');
    }

    // Tạo bill mới với status CANCELED
    final updatedBill = Bill(
      id: _mockBills[billIndex].id,
      userId: _mockBills[billIndex].userId,
      customerId: _mockBills[billIndex].customerId,
      nameUser: _mockBills[billIndex].nameUser,
      totalValue: _mockBills[billIndex].totalValue,
      totalPayment: _mockBills[billIndex].totalPayment,
      status: 'CANCELED',
      dateEst: _mockBills[billIndex].dateEst,
      details: _mockBills[billIndex].details,
    );

    _mockBills[billIndex] = updatedBill;
    return updatedBill;
  }

  // CÁC PHƯƠNG THỨC BỔ SUNG

  static Future<Bill> updateBillStatus(int billId, String status) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final billIndex = _mockBills.indexWhere((bill) => bill.id == billId);

    if (billIndex == -1) {
      throw Exception('Bill not found with ID: $billId');
    }

    final updatedBill = Bill(
      id: _mockBills[billIndex].id,
      userId: _mockBills[billIndex].userId,
      customerId: _mockBills[billIndex].customerId,
      nameUser: _mockBills[billIndex].nameUser,
      totalValue: _mockBills[billIndex].totalValue,
      totalPayment: _mockBills[billIndex].totalPayment,
      status: status,
      dateEst: _mockBills[billIndex].dateEst,
      details: _mockBills[billIndex].details,
    );

    _mockBills[billIndex] = updatedBill;
    return updatedBill;
  }

  static Future<List<Bill>> getBillsByStatus(String status) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final filteredBills =
        _mockBills.where((bill) => bill.status == status).toList();
    return filteredBills;
  }

  static Future<List<Bill>> getBillsByCustomer(int customerId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final filteredBills =
        _mockBills.where((bill) => bill.customerId == customerId).toList();
    return filteredBills;
  }

  static Future<List<Bill>> getUnpaidBills() async {
    await Future.delayed(const Duration(milliseconds: 300));

    final unpaidBills =
        _mockBills.where((bill) => !bill.isPaid && !bill.isCanceled).toList();
    return unpaidBills;
  }

  static Future<Bill> addPaymentToBill(int billId, double amount) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final billIndex = _mockBills.indexWhere((bill) => bill.id == billId);

    if (billIndex == -1) {
      throw Exception('Bill not found with ID: $billId');
    }

    final currentBill = _mockBills[billIndex];
    final newTotalPayment = currentBill.totalPayment + amount;

    // Tự động cập nhật status thành PAID nếu đã thanh toán đủ
    String newStatus = currentBill.status;
    if (newTotalPayment >= currentBill.totalValue) {
      newStatus = 'PAID';
    }

    final updatedBill = Bill(
      id: currentBill.id,
      userId: currentBill.userId,
      customerId: currentBill.customerId,
      nameUser: currentBill.nameUser,
      totalValue: currentBill.totalValue,
      totalPayment: newTotalPayment,
      status: newStatus,
      dateEst: currentBill.dateEst,
      details: currentBill.details,
    );

    _mockBills[billIndex] = updatedBill;
    return updatedBill;
  }

  // Phương thức để xóa bill (dùng cho testing)
  static Future<void> clearMockData() async {
    _mockBills.clear();
    _nextBillId = 1;
    _nextBillDetailId = 1;

    // Thêm lại dữ liệu mẫu
    _mockBills.addAll([
      Bill(
        id: 1,
        userId: 1,
        customerId: 101,
        nameUser: 'Nguyễn Văn A',
        totalValue: 500000,
        totalPayment: 500000,
        status: 'PAID',
        dateEst: DateTime(2024, 1, 15),
        details: [
          BillDetail(
            id: 1,
            billId: 1,
            itemId: 1,
            typeItem: ItemType.PRODUCT,
            price: 200000,
            discountPercent: 0,
            quantity: 1,
          ),
          BillDetail(
            id: 2,
            billId: 1,
            itemId: 2,
            typeItem: ItemType.SERVICE,
            price: 300000,
            discountPercent: 10,
            quantity: 1,
          ),
        ],
      ),
    ]);
  }
}
