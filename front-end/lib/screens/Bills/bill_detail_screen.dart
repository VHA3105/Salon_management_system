import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import './bill_model.dart';

import '../../screens/payments/payment_model.dart';
import '../../screens/payments/payment.dart';

class BillDetailScreen extends StatefulWidget {
  final int billId;

  const BillDetailScreen({
    Key? key,
    required this.billId,
  }) : super(key: key);

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  late Bill _bill;
  List<Payment> _payments = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }

  void _loadMockData() {
    // Mock bill data - CHỈ DÙNG nameUser, KHÔNG DÙNG customerName
    _bill = Bill(
      id: widget.billId,
      userId: 1,
      customerId: 123,
      nameUser: 'Nguyễn Văn A', // Dùng cho cả khách hàng
      totalValue: 850000,
      totalPayment: 500000,
      status: 'PENDING',
      dateEst: DateTime.now().subtract(const Duration(hours: 2)),
      details: [
        BillDetail(
          id: 1,
          billId: widget.billId,
          itemId: 101,
          typeItem: ItemType.SERVICE,
          price: 300000,
          discountPercent: 0,
          quantity: 1,
        ),
        BillDetail(
          id: 2,
          billId: widget.billId,
          itemId: 102,
          typeItem: ItemType.SERVICE,
          price: 250000,
          discountPercent: 10,
          quantity: 1,
        ),
        BillDetail(
          id: 3,
          billId: widget.billId,
          itemId: 201,
          typeItem: ItemType.PRODUCT,
          price: 150000,
          discountPercent: 5,
          quantity: 2,
        ),
      ],
    );

    // Mock payments data
    _payments = [
      Payment(
        id: 1,
        billId: widget.billId,
        total: 500000,
        method: PaymentMethod.CASH,
        isRefund: false,
        status: PaymentStatus.COMPLETED,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  // Thêm payment mới vào danh sách
  void _addNewPayment(double amount) {
    final newPayment = Payment(
      id: _payments.length + 1,
      billId: widget.billId,
      total: amount,
      method: PaymentMethod.CASH,
      isRefund: false,
      status: PaymentStatus.COMPLETED,
      createdAt: DateTime.now(),
      note: 'Thanh toán từ màn hình chi tiết',
    );

    setState(() {
      _payments.add(newPayment);
    });
  }

  // Cập nhật trạng thái bill sau khi thanh toán
  void _updateBillStatusAfterPayment(double paymentAmount) {
    final double currentPaidAmount = _payments
        .where((payment) =>
            !payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);

    final double newTotalPayment = currentPaidAmount;
    final bool isFullyPaid = newTotalPayment >= _bill.totalValue;

    setState(() {
      _bill = Bill(
        id: _bill.id,
        userId: _bill.userId,
        customerId: _bill.customerId,
        nameUser: _bill.nameUser, // CHỈ DÙNG nameUser
        totalValue: _bill.totalValue,
        totalPayment: newTotalPayment,
        status: isFullyPaid ? 'PAID' : 'PENDING',
        dateEst: _bill.dateEst,
        details: _bill.details,
      );
    });

    print('Bill status updated:');
    print('- New total payment: $newTotalPayment');
    print('- Bill total value: ${_bill.totalValue}');
    print('- New status: ${_bill.status}');
    print('- Is fully paid: $isFullyPaid');
  }

  void _navigateToPayment() {
    // Tạo invoiceData từ bill hiện tại - CHỈ DÙNG nameUser
    final Map<String, dynamic> invoiceData = {
      'invoiceNumber': 'HD-${_bill.id}',
      'customerName': _bill.nameUser ?? 'Khách lẻ', // DÙNG nameUser
      'customerPhone': '',
      'total': _bill.totalValue,
    };

    // Tính số tiền còn lại
    final double remainingAmount = _getRemainingAmount();

    // Navigate to payment screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          billId: widget.billId,
          invoiceData: invoiceData,
          initialTotal: remainingAmount,
          onPaymentSuccess: () {
            // Callback khi thanh toán thành công
            print('Payment successful for bill ${widget.billId}');

            // THÊM PAYMENT MOCK VÀO DANH SÁCH
            _addNewPayment(remainingAmount);

            // Cập nhật trạng thái bill
            _updateBillStatusAfterPayment(remainingAmount);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thanh toán thành công!'),
                backgroundColor: AppTheme.successColor,
                duration: Duration(seconds: 3),
              ),
            );
          },
        ),
      ),
    );
  }

  double _getRemainingAmount() {
    final double paidAmount = _payments
        .where((payment) =>
            !payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);

    final double refundAmount = _payments
        .where((payment) =>
            payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);

    final double netPaidAmount = paidAmount - refundAmount;
    final double remaining = _bill.totalValue - netPaidAmount;

    print('Remaining amount calculation:');
    print('- Paid: $paidAmount');
    print('- Refund: $refundAmount');
    print('- Net paid: $netPaidAmount');
    print('- Total value: ${_bill.totalValue}');
    print('- Remaining: $remaining');

    return remaining;
  }

  // Method reload bill data - CẬP NHẬT TRẠNG THÁI SAU THANH TOÁN
  void _loadBillData() {
    if (mounted) {
      setState(() {
        // Tính lại số tiền đã thanh toán
        final double paidAmount = _payments
            .where((payment) =>
                !payment.isRefund && payment.status == PaymentStatus.COMPLETED)
            .fold(0, (sum, payment) => sum + payment.total);

        // Cập nhật trạng thái bill dựa trên số tiền đã thanh toán
        if (paidAmount >= _bill.totalValue) {
          // Đã thanh toán đủ - chuyển sang trạng thái PAID
          _bill = Bill(
            id: _bill.id,
            userId: _bill.userId,
            customerId: _bill.customerId,
            nameUser: _bill.nameUser, // CHỈ DÙNG nameUser
            totalValue: _bill.totalValue,
            totalPayment: paidAmount,
            status: 'PAID',
            dateEst: _bill.dateEst,
            details: _bill.details,
          );
        } else if (paidAmount > 0) {
          // Đã thanh toán một phần - giữ nguyên PENDING
          _bill = Bill(
            id: _bill.id,
            userId: _bill.userId,
            customerId: _bill.customerId,
            nameUser: _bill.nameUser, // CHỈ DÙNG nameUser
            totalValue: _bill.totalValue,
            totalPayment: paidAmount,
            status: 'PENDING',
            dateEst: _bill.dateEst,
            details: _bill.details,
          );
        }
      });
    }
  }

  void _cancelBill() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hủy hóa đơn'),
        content: const Text(
            'Bạn có chắc chắn muốn hủy hóa đơn này? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Có, hủy hóa đơn'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _isLoading = true;
      });

      // Mock delay
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _bill = Bill(
          id: _bill.id,
          userId: _bill.userId,
          customerId: _bill.customerId,
          nameUser: _bill.nameUser, // CHỈ DÙNG nameUser
          totalValue: _bill.totalValue,
          totalPayment: _bill.totalPayment,
          status: 'CANCELED',
          dateEst: _bill.dateEst,
          details: _bill.details,
        );
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hủy hóa đơn thành công'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double paidAmount = _payments
        .where((payment) =>
            !payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);

    final double refundAmount = _payments
        .where((payment) =>
            payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);

    final double netPaidAmount = paidAmount - refundAmount;
    final double remainingAmount = _bill.totalValue - netPaidAmount;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Hóa đơn #${_bill.id}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Bill Header
            CustomCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Thông tin hóa đơn',
                        style: AppTheme.headlineSmall,
                      ),
                      _buildStatusChip(_bill.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow('Khách hàng',
                      _bill.nameUser ?? 'Khách lẻ'), // DÙNG nameUser
                  if (_bill.customerId != null)
                    _buildInfoRow('Mã KH', _bill.customerId.toString()),
                  _buildInfoRow('Ngày tạo', _formatDate(_bill.dateEst)),
                  _buildInfoRow(
                      'Tổng giá trị', '${_formatCurrency(_bill.totalValue)}đ'),
                  _buildInfoRow(
                      'Đã thanh toán', '${_formatCurrency(netPaidAmount)}đ'),
                  if (refundAmount > 0)
                    _buildInfoRow(
                      'Đã hoàn tiền',
                      '${_formatCurrency(refundAmount)}đ',
                      valueColor: AppTheme.errorColor,
                    ),
                  if (remainingAmount > 0)
                    _buildInfoRow(
                      'Còn lại',
                      '${_formatCurrency(remainingAmount)}đ',
                      valueColor: AppTheme.warningColor,
                      valueStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  if (remainingAmount <= 0 && netPaidAmount > 0)
                    _buildInfoRow(
                      'Trạng thái',
                      'Đã thanh toán đủ',
                      valueColor: AppTheme.successColor,
                      valueStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Bill Items
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Dịch vụ & Sản phẩm',
                style: AppTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),

            if (_bill.details.isEmpty)
              const CustomCard(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Không có dịch vụ/sản phẩm nào trong hóa đơn',
                    style: AppTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._bill.details
                  .map((detail) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildBillItem(detail),
                      ))
                  .toList(),

            const SizedBox(height: 24),

            // Payment History
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lịch sử thanh toán',
                style: AppTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 16),

            if (_payments.isEmpty)
              const CustomCard(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Chưa có giao dịch thanh toán nào',
                    style: AppTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._payments
                  .map((payment) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _buildPaymentItem(payment),
                      ))
                  .toList(),

            const SizedBox(height: 24),

            // Action Buttons
            if (remainingAmount > 0 && !_bill.isCanceled)
              Column(
                children: [
                  CustomButton(
                    text: 'Thanh toán ${_formatCurrency(remainingAmount)}đ',
                    icon: Icons.payment,
                    onPressed: _navigateToPayment,
                  ),
                  const SizedBox(height: 12),
                ],
              ),

            if (!_bill.isCanceled)
              CustomButton(
                text: 'Hủy hóa đơn',
                icon: Icons.cancel,
                variant: ButtonVariant.outlined,
                backgroundColor: AppTheme.errorColor,
                onPressed: _isLoading ? null : _cancelBill,
                isLoading: _isLoading,
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;
    String statusText;

    switch (status) {
      case 'PAID':
        backgroundColor = AppTheme.successColor.withOpacity(0.1);
        textColor = AppTheme.successColor;
        statusText = 'Đã thanh toán';
        break;
      case 'CANCELED':
        backgroundColor = AppTheme.errorColor.withOpacity(0.1);
        textColor = AppTheme.errorColor;
        statusText = 'Đã hủy';
        break;
      default:
        backgroundColor = AppTheme.warningColor.withOpacity(0.1);
        textColor = AppTheme.warningColor;
        statusText = 'Chờ thanh toán';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color? valueColor,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: valueStyle ??
                  AppTheme.bodyMedium.copyWith(
                    color: valueColor ?? AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillItem(BillDetail detail) {
    // Tạo tên item dựa trên type và id
    String itemName = _getItemName(detail);

    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _buildItemTypeIcon(detail.typeItem),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          itemName,
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mã #${detail.itemId} • Loại: ${_getItemTypeLabel(detail.typeItem)}',
                    style: AppTheme.bodySmall,
                  ),
                  if (detail.discountPercent > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Giảm giá: ${detail.discountPercent}%',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  if (detail.quantity > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Số lượng: ${detail.quantity}',
                        style: AppTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_formatCurrency(detail.finalPrice * detail.quantity)}đ',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                if (detail.discountPercent > 0)
                  Text(
                    '${_formatCurrency(detail.price * detail.quantity)}đ',
                    style: AppTheme.bodySmall.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getItemName(BillDetail detail) {
    // Tạo tên item dựa trên type và id
    switch (detail.typeItem) {
      case ItemType.SERVICE:
        return 'Dịch vụ #${detail.itemId}';
      case ItemType.PRODUCT:
        return 'Sản phẩm #${detail.itemId}';
      case ItemType.PLAN:
        return 'Gói cước #${detail.itemId}';
      default:
        return 'Item #${detail.itemId}';
    }
  }

  Widget _buildItemTypeIcon(ItemType type) {
    IconData icon;
    Color color;

    switch (type) {
      case ItemType.SERVICE:
        icon = Icons.medical_services;
        color = AppTheme.primaryColor;
        break;
      case ItemType.PRODUCT:
        icon = Icons.shopping_bag;
        color = AppTheme.successColor;
        break;
      case ItemType.PLAN:
        icon = Icons.assignment;
        color = AppTheme.warningColor;
        break;
      default:
        icon = Icons.category;
        color = AppTheme.textSecondary;
    }

    return Icon(icon, size: 20, color: color);
  }

  Widget _buildPaymentItem(Payment payment) {
    return CustomCard(
      color: payment.isRefund
          ? AppTheme.errorColor.withOpacity(0.1)
          : AppTheme.successColor.withOpacity(0.1),
      child: ListTile(
        leading: Icon(
          payment.isRefund ? Icons.assignment_return : Icons.payment,
          color: payment.isRefund ? AppTheme.errorColor : AppTheme.successColor,
          size: 28,
        ),
        title: Text(
          '${_formatCurrency(payment.total)}đ',
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getPaymentMethodLabel(payment.method),
              style: AppTheme.bodySmall,
            ),
            const SizedBox(height: 2),
            Text(
              _formatDateTime(payment.createdAt ?? DateTime.now()),
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            if (payment.note != null && payment.note!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Ghi chú: ${payment.note}',
                  style: AppTheme.bodySmall.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: payment.isRefund
                ? AppTheme.errorColor.withOpacity(0.2)
                : AppTheme.successColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            payment.isRefund ? 'Hoàn tiền' : 'Thanh toán',
            style: TextStyle(
              color: payment.isRefund
                  ? AppTheme.errorColor
                  : AppTheme.successColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getItemTypeLabel(ItemType type) {
    switch (type) {
      case ItemType.SERVICE:
        return 'Dịch vụ';
      case ItemType.PRODUCT:
        return 'Sản phẩm';
      case ItemType.PLAN:
        return 'Gói cước';
      default:
        return 'Khác';
    }
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.CASH:
        return 'Tiền mặt';
      case PaymentMethod.CREDIT_CARD:
        return 'Thẻ tín dụng';
      case PaymentMethod.BANK_TRANSFER:
        return 'Chuyển khoản';
      case PaymentMethod.E_WALLET:
        return 'Ví điện tử';
      default:
        return 'Không xác định';
    }
  }
}
