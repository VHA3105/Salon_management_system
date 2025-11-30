import 'package:flutter/material.dart';
import './bill_model.dart';
import './bill_service.dart';
import '/screens/payments/payment_service.dart';
import '/screens/payments/payment.dart';
import '/screens/payments/payment_model.dart';

import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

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
  late Future<Bill> _billFuture;
  List<Payment> _payments = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBillData();
  }

  void _loadBillData() {
    setState(() {
      _billFuture = BillService.getBillById(widget.billId);
    });
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    try {
      final payments = await PaymentService.getPaymentsByBill(widget.billId);
      setState(() {
        _payments = payments;
      });
    } catch (e) {
      print('Failed to load payments: $e');
    }
  }

  void _navigateToPayment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          billId: widget.billId,
          invoiceData: _createInvoiceData(),
          initialTotal: _getBillTotal(),
        ),
      ),
    ).then((_) {
      // Reload data when returning from payment
      _loadBillData();
    });
  }

  Map<String, dynamic> _createInvoiceData() {
    return {
      'invoiceNumber': 'HD-${widget.billId}',
      'customerName': 'Khách lẻ',
      'customerPhone': 'N/A',
    };
  }

  double _getBillTotal() {
    return _getBillFromFuture()?.totalValue ?? 0.0;
  }

  Bill? _getBillFromFuture() {
    try {
      // This is a workaround to get the bill from the future
      // In a real app, you might want to use a state management solution
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chi tiết hóa đơn',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: FutureBuilder<Bill>(
        future: _billFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingIndicator();
          }

          if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }

          final bill = snapshot.data!;
          return _buildBillDetail(bill);
        },
      ),
    );
  }

  Widget _buildBillDetail(Bill bill) {
    final double paidAmount = _payments
        .where((payment) => !payment.isRefund)
        .fold(0, (sum, payment) => sum + payment.total);

    final double refundAmount = _payments
        .where((payment) => payment.isRefund)
        .fold(0, (sum, payment) => sum + payment.total);

    final double netPaidAmount = paidAmount - refundAmount;
    final double remainingAmount = bill.totalValue - netPaidAmount;

    return SingleChildScrollView(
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
                    Text(
                      'Hóa đơn #${bill.id}',
                      style: AppTheme.headlineSmall,
                    ),
                    _buildStatusChip(bill.status),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInfoRow('Nhân viên', bill.nameUser ?? 'N/A'),
                _buildInfoRow('Ngày tạo', _formatDate(bill.dateEst)),
                _buildInfoRow(
                    'Tổng giá trị', '${_formatCurrency(bill.totalValue)}đ'),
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

          if (bill.details.isEmpty)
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
            ...bill.details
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
          if (remainingAmount > 0 && !bill.isCanceled)
            CustomButton(
              text: 'Thanh toán ${_formatCurrency(remainingAmount)}đ',
              icon: Icons.payment,
              onPressed: _navigateToPayment,
            ),

          if (remainingAmount > 0 && !bill.isCanceled)
            const SizedBox(height: 12),

          if (!bill.isCanceled)
            CustomButton(
              text: 'Hủy hóa đơn',
              icon: Icons.cancel,
              variant: ButtonVariant.outlined,
              backgroundColor: AppTheme.errorColor,
              onPressed: _isLoading ? null : _cancelBill,
              isLoading: _isLoading,
            ),

          if (bill.isCanceled)
            CustomCard(
              color: AppTheme.errorColor.withOpacity(0.1),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.info, color: AppTheme.errorColor),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Hóa đơn đã bị hủy',
                        style: TextStyle(
                          color: AppTheme.errorColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 40),
        ],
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
                      Text(
                        'Mã #${detail.itemId}',
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Loại: ${_getItemTypeLabel(detail.typeItem)}',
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
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_formatCurrency(detail.finalPrice)}đ',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                if (detail.discountPercent > 0)
                  Text(
                    '${_formatCurrency(detail.price)}đ',
                    style: AppTheme.bodySmall.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                if (detail.quantity > 1)
                  Text(
                    'SL: ${detail.quantity}',
                    style: AppTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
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

      try {
        await BillService.cancelBill(widget.billId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Hủy hóa đơn thành công'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          _loadBillData(); // Reload bill data
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hủy hóa đơn thất bại: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
          ),
          SizedBox(height: 16),
          Text(
            'Đang tải thông tin hóa đơn...',
            style: AppTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              'Không thể tải thông tin hóa đơn',
              style: AppTheme.headlineSmall.copyWith(
                color: AppTheme.errorColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Thử lại',
              icon: Icons.refresh,
              onPressed: _loadBillData,
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Quay lại',
              icon: Icons.arrow_back,
              variant: ButtonVariant.outlined,
              onPressed: () => Navigator.pop(context),
            ),
          ],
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
