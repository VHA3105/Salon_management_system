import 'package:flutter/material.dart';
import './payment_model.dart';
import './payment_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class PaymentDetailScreen extends StatefulWidget {
  final int paymentId;
  final Payment? initialPayment;

  const PaymentDetailScreen({
    Key? key,
    required this.paymentId,
    this.initialPayment,
  }) : super(key: key);

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  late Future<Payment> _paymentFuture;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPayment != null) {
      _paymentFuture = Future.value(widget.initialPayment);
    } else {
      _loadPayment();
    }
  }

  void _loadPayment() {
    setState(() {
      _paymentFuture = PaymentService.getPaymentById(widget.paymentId);
    });
  }

  void _processRefund() async {
    final payment = await _paymentFuture;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận hoàn tiền'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Số tiền: ${_formatCurrency(payment.total)}đ'),
            Text('Phương thức: ${_getPaymentMethodLabel(payment.method)}'),
            const SizedBox(height: 8),
            const Text('Bạn có chắc chắn muốn hoàn tiền cho giao dịch này?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Hoàn tiền'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final refundDto = CreatePaymentDto(
        billId: payment.billId,
        total: payment.total,
        method: payment.method,
        isRefund: true,
      );

      await PaymentService.createPayment(refundDto);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hoàn tiền thành công!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }

      // Reload payment data
      _loadPayment();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hoàn tiền thất bại: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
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
          'Chi tiết thanh toán',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long, color: Colors.black),
            onPressed: _printReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadPayment,
          ),
        ],
      ),
      body: FutureBuilder<Payment>(
        future: _paymentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingIndicator();
          }

          if (snapshot.hasError) {
            return _buildErrorWidget(snapshot.error.toString());
          }

          final payment = snapshot.data!;
          return _buildPaymentDetail(payment);
        },
      ),
    );
  }

  Widget _buildPaymentDetail(Payment payment) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        children: [
          // Payment Status Card
          CustomCard(
            color: payment.isRefund
                ? AppTheme.errorColor.withOpacity(0.1)
                : AppTheme.successColor.withOpacity(0.1),
            child: Column(
              children: [
                Icon(
                  payment.isRefund
                      ? Icons.assignment_return
                      : Icons.check_circle,
                  size: 64,
                  color: payment.isRefund
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                ),
                const SizedBox(height: 16),
                Text(
                  payment.isRefund ? 'ĐÃ HOÀN TIỀN' : 'THANH TOÁN THÀNH CÔNG',
                  style: AppTheme.headlineSmall.copyWith(
                    color: payment.isRefund
                        ? AppTheme.errorColor
                        : AppTheme.successColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '${_formatCurrency(payment.total)}đ',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: payment.isRefund
                        ? AppTheme.errorColor
                        : AppTheme.successColor,
                  ),
                ),
                const SizedBox(height: 8),
                if (payment.createdAt != null)
                  Text(
                    _formatDateTime(payment.createdAt!),
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Payment Information
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Thông tin thanh toán',
              style: AppTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              children: [
                _buildDetailRow('Mã giao dịch', '#${payment.id}'),
                _buildDetailRow('Mã hóa đơn', '#${payment.billId}'),
                _buildDetailRow(
                  'Phương thức thanh toán',
                  _getPaymentMethodLabel(payment.method),
                ),
                _buildDetailRow(
                  'Trạng thái',
                  payment.isRefund ? 'Đã hoàn tiền' : 'Thành công',
                  valueColor: payment.isRefund
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                  valueStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                _buildDetailRow(
                  'Số tiền',
                  '${_formatCurrency(payment.total)}đ',
                  valueStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppTheme.primaryColor,
                  ),
                ),
                if (payment.createdAt != null)
                  _buildDetailRow(
                    'Thời gian giao dịch',
                    _formatDateTime(payment.createdAt!),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Additional Information
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Thông tin bổ sung',
              style: AppTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              children: [
                _buildDetailRow(
                  'Loại giao dịch',
                  payment.isRefund ? 'Hoàn tiền' : 'Thanh toán',
                ),
                _buildDetailRow(
                  'Ảnh hưởng đến hóa đơn',
                  payment.isRefund
                      ? 'Giảm số tiền đã thanh toán'
                      : 'Tăng số tiền đã thanh toán',
                ),
                if (!payment.isRefund)
                  _buildDetailRow(
                    'Có thể hoàn tiền',
                    'Có',
                    valueColor: AppTheme.successColor,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Action Buttons
          if (!payment.isRefund) ...[
            CustomButton(
              text: 'Yêu cầu hoàn tiền',
              icon: Icons.assignment_return,
              backgroundColor: AppTheme.errorColor,
              onPressed: _processRefund,
              isLoading: _isProcessing,
            ),
            const SizedBox(height: 16),
          ],

          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'In biên lai',
                  icon: Icons.receipt_long,
                  variant: ButtonVariant.outlined,
                  onPressed: _printReceipt,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Chia sẻ',
                  icon: Icons.share,
                  variant: ButtonVariant.outlined,
                  onPressed: _shareReceipt,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          CustomButton(
            text: 'Xem hóa đơn',
            icon: Icons.receipt,
            variant: ButtonVariant.outlined,
            onPressed: () => _viewBill(payment.billId),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    TextStyle? valueStyle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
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
            'Đang tải thông tin thanh toán...',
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
              'Không thể tải thông tin thanh toán',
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
              onPressed: _loadPayment,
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

  void _printReceipt() {
    // TODO: Implement print receipt functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chức năng in biên lai đang được phát triển'),
      ),
    );
  }

  void _shareReceipt() {
    // TODO: Implement share receipt functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chức năng chia sẻ đang được phát triển'),
      ),
    );
  }

  void _viewBill(int billId) {
    // TODO: Implement navigation to bill detail
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Điều hướng đến hóa đơn #$billId'),
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.CASH:
        return 'Tiền mặt';
      case PaymentMethod.CREDIT_CARD:
        return 'Thẻ tín dụng';
      case PaymentMethod.BANK_TRANSFER:
        return 'Chuyển khoản ngân hàng';
      case PaymentMethod.E_WALLET:
        return 'Ví điện tử';
    }
  }
}
