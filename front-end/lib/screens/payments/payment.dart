import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import './payment_model.dart';
import './payment_service.dart';
import './payment_detail_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int billId;
  final Map<String, dynamic> invoiceData;
  final double initialTotal;
  final VoidCallback? onPaymentSuccess;

  const PaymentScreen({
    Key? key,
    required this.billId,
    required this.invoiceData,
    required this.initialTotal,
    this.onPaymentSuccess,
  }) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = AppConstants.paymentCash;
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isSplitPayment = false;
  int _splitCount = 2;
  bool _isProcessing = false;
  List<Payment> _existingPayments = [];

  @override
  void initState() {
    super.initState();
    _loadExistingPayments();
  }

  Future<void> _loadExistingPayments() async {
    try {
      final payments = await PaymentService.getPaymentsByBill(widget.billId);
      setState(() {
        _existingPayments = payments;
      });
    } catch (e) {
      print('Failed to load existing payments: $e');
      // Tạm thời sử dụng dữ liệu mẫu cho demo
      _existingPayments = [];
    }
  }

  double get _subtotal => widget.initialTotal;

  double get _discount {
    return double.tryParse(_discountController.text) ?? 0;
  }

  double get _total {
    return _subtotal - _discount;
  }

  double get _remainingAmount {
    final double paidAmount = _existingPayments
        .where((payment) =>
            !payment.isRefund && payment.status == PaymentStatus.COMPLETED)
        .fold(0, (sum, payment) => sum + payment.total);
    return _total - paidAmount;
  }

  // Kiểm tra điều kiện chia thanh toán
  bool get _canSplitPayment {
    // Chỉ được chia thanh toán nếu chưa có thanh toán nào trước đó
    if (_existingPayments.isNotEmpty) return false;

    // Chỉ được chia thành 2 lần
    if (_splitCount != 2) return false;

    // Chỉ được chia với hóa đơn từ 4 triệu trở lên
    if (_total < 4000000) return false;

    return true;
  }

  // Tính số tiền phải thanh toán lần đầu (ít nhất 1 dịch vụ)
  double get _minFirstPayment {
    // Giả sử giá dịch vụ nhỏ nhất là 50,000đ
    const double minServicePrice = 50000;
    return minServicePrice;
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
          onPressed: _isProcessing ? null : () => Navigator.pop(context),
        ),
        title: const Text(
          'Thanh toán',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: _isProcessing
          ? _buildLoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Invoice Information
                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Hóa đơn',
                              style: AppTheme.headlineSmall,
                            ),
                            Text(
                              widget.invoiceData['invoiceNumber'] ??
                                  'HD-${widget.billId}',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(),
                        const SizedBox(height: 8),
                        InfoRow(
                          label: 'Khách hàng',
                          value:
                              widget.invoiceData['customerName'] ?? 'Khách lẻ',
                          icon: Icons.person_outline,
                        ),
                        InfoRow(
                          label: 'Số điện thoại',
                          value: widget.invoiceData['customerPhone'] ?? 'N/A',
                          icon: Icons.phone_outlined,
                        ),
                        InfoRow(
                          label: 'Tổng hóa đơn',
                          value: '${_formatCurrency(widget.initialTotal)}đ',
                          icon: Icons.receipt,
                        ),
                        if (_existingPayments.isNotEmpty) ...[
                          InfoRow(
                            label: 'Đã thanh toán',
                            value:
                                '${_formatCurrency(_existingPayments.where((p) => !p.isRefund && p.status == PaymentStatus.COMPLETED).fold(0, (sum, p) => sum + p.total))}đ',
                            icon: Icons.payment,
                          ),
                          InfoRow(
                            label: 'Còn lại',
                            value: '${_formatCurrency(_remainingAmount)}đ',
                            icon: Icons.account_balance_wallet,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Existing Payments
                  // Existing Payments - SỬA ĐOẠN NÀY
                  if (_existingPayments.isNotEmpty) ...[
                    const Text(
                      'Lịch sử thanh toán',
                      style: AppTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    ..._existingPayments.map((payment) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentDetailScreen(
                                  paymentId: payment.id,
                                  initialPayment: payment,
                                ),
                              ),
                            ).then((value) {
                              // Khi trở về từ PaymentDetailScreen, reload lại payments
                              if (value == true) {
                                _loadExistingPayments();
                              }
                            });
                          },
                          child: CustomCard(
                            color: _getPaymentCardColor(payment),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              payment.isRefund
                                                  ? Icons.assignment_return
                                                  : _getPaymentStatusIcon(
                                                      payment.status),
                                              size: 20,
                                              color: _getPaymentStatusColor(
                                                  payment.status),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${_getPaymentMethodLabel(payment.method)}${payment.isRefund ? ' (Hoàn tiền)' : ''}',
                                                style:
                                                    AppTheme.bodyLarge.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: _getPaymentStatusColor(
                                                      payment.status),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${_formatCurrency(payment.total)}đ',
                                          style: AppTheme.bodyMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        if (payment.note != null &&
                                            payment.note!.isNotEmpty)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              payment.note!,
                                              style:
                                                  AppTheme.bodySmall.copyWith(
                                                color: AppTheme.textSecondary,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ),
                                        if (payment.createdAt != null)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              '${_formatDate(payment.createdAt!)} • ${_getPaymentStatusText(payment.status)}',
                                              style:
                                                  AppTheme.bodySmall.copyWith(
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.arrow_forward_ios,
                                        color: AppTheme.primaryColor,
                                        size: 16,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Chi tiết',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],

                  // Discount
                  CustomTextField(
                    controller: _discountController,
                    labelText: 'Giảm giá',
                    hintText: 'Nhập số tiền giảm giá',
                    prefixIcon: Icons.discount,
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 16),

                  // Payment Summary
                  CustomCard(
                    color: AppTheme.primaryLight.withOpacity(0.3),
                    child: Column(
                      children: [
                        _buildSummaryRow('Tổng hóa đơn', _subtotal),
                        if (_discount > 0) ...[
                          const SizedBox(height: 8),
                          _buildSummaryRow('Giảm giá', -_discount,
                              color: AppTheme.errorColor),
                        ],
                        if (_existingPayments.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          _buildSummaryRow(
                            'Đã thanh toán',
                            _existingPayments
                                .where((p) =>
                                    !p.isRefund &&
                                    p.status == PaymentStatus.COMPLETED)
                                .fold(0, (sum, p) => sum + p.total),
                            color: AppTheme.successColor,
                          ),
                        ],
                        const Divider(height: 24),
                        _buildSummaryRow(
                          _existingPayments.isEmpty
                              ? 'Tổng thanh toán'
                              : 'Cần thanh toán',
                          _existingPayments.isEmpty ? _total : _remainingAmount,
                          isTotal: true,
                        ),

                        // Hiển thị thông tin chia thanh toán nếu có
                        if (_isSplitPayment && _canSplitPayment) ...[
                          const Divider(height: 24),
                          _buildSplitPaymentInfo(),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment Method
                  const Text(
                    'Phương thức thanh toán',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentMethodOption(
                    AppConstants.paymentCash,
                    'Tiền mặt',
                    Icons.money,
                    PaymentMethod.CASH,
                  ),
                  _buildPaymentMethodOption(
                    AppConstants.paymentCard,
                    'Thẻ tín dụng',
                    Icons.credit_card,
                    PaymentMethod.CREDIT_CARD,
                  ),
                  _buildPaymentMethodOption(
                    AppConstants.paymentTransfer,
                    'Chuyển khoản',
                    Icons.account_balance,
                    PaymentMethod.BANK_TRANSFER,
                  ),
                  _buildPaymentMethodOption(
                    'e_wallet',
                    'Ví điện tử',
                    Icons.wallet,
                    PaymentMethod.E_WALLET,
                  ),
                  const SizedBox(height: 16),

                  // Split Payment Option (only for new payments)
                  if (_existingPayments.isEmpty) ...[
                    CustomCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CheckboxListTile(
                            value: _isSplitPayment,
                            onChanged: (value) {
                              setState(() {
                                _isSplitPayment = value!;
                              });
                            },
                            title: const Text(
                              'Chia thanh toán',
                              style: AppTheme.bodyLarge,
                            ),
                            subtitle: _isSplitPayment
                                ? _canSplitPayment
                                    ? Text('Chia thành $_splitCount lần')
                                    : Text(
                                        'Không đủ điều kiện chia thanh toán',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.errorColor,
                                        ),
                                      )
                                : const Text('Chia thành 2 lần thanh toán'),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),

                          // Hiển thị thông báo điều kiện không đạt
                          if (_isSplitPayment && !_canSplitPayment) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.errorColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.info,
                                            color: AppTheme.errorColor,
                                            size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Điều kiện chia thanh toán:',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.errorColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '• Chỉ được chia thành 2 lần\n• Hóa đơn từ 4,000,000đ trở lên\n• Chưa có thanh toán nào trước đó',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.errorColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          if (_isSplitPayment && _canSplitPayment) ...[
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  const Text('Số lần: '),
                                  const SizedBox(width: 16),
                                  DropdownButton<int>(
                                    value: _splitCount,
                                    items: [2].map((count) {
                                      return DropdownMenuItem(
                                        value: count,
                                        child: Text('$count lần'),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _splitCount = value!;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Note
                  CustomTextField(
                    controller: _noteController,
                    labelText: 'Ghi chú thanh toán',
                    hintText: 'Nhập ghi chú (nếu có)',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Payment Button
                  if (_remainingAmount > 0) ...[
                    CustomButton(
                      text: _getPaymentButtonText(),
                      icon: Icons.check_circle,
                      onPressed: _remainingAmount > 0 ? _processPayment : null,
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_remainingAmount <= 0) ...[
                    CustomCard(
                      color: AppTheme.successColor.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: AppTheme.successColor),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Hóa đơn đã được thanh toán đủ',
                                style: AppTheme.bodyLarge.copyWith(
                                  color: AppTheme.successColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  String _getPaymentButtonText() {
    if (_existingPayments.isEmpty) {
      return 'Xác nhận thanh toán';
    } else {
      return 'Thanh toán thêm';
    }
  }

  Widget _buildSplitPaymentInfo() {
    final double splitAmount = _total / _splitCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Chi tiết chia thanh toán:',
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        _buildSummaryRow('Lần 1 (Thanh toán ngay)', splitAmount),
        _buildSummaryRow('Lần 2 (Thanh toán sau)', splitAmount),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.infoColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              const Icon(Icons.info, color: AppTheme.infoColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Lần thanh toán đầu tiên phải đủ cho ít nhất 1 dịch vụ',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.infoColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
            'Đang xử lý thanh toán...',
            style: AppTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount,
      {bool isTotal = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal ? AppTheme.headlineSmall : AppTheme.bodyMedium,
          ),
          Text(
            '${_formatCurrency(amount)}đ',
            style: isTotal
                ? AppTheme.headlineSmall.copyWith(
                    color: color ?? AppTheme.primaryColor,
                  )
                : AppTheme.bodyMedium.copyWith(
                    color: color ?? AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodOption(
      String method, String label, IconData icon, PaymentMethod paymentMethod) {
    final bool isSelected = _selectedPaymentMethod == method;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedPaymentMethod = method;
          });
        },
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryColor.withOpacity(0.1)
                : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTheme.bodyLarge.copyWith(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.textPrimary,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryColor,
                ),
            ],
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
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.COMPLETED:
        return AppTheme.successColor;
      case PaymentStatus.PENDING:
        return AppTheme.warningColor;
      case PaymentStatus.CANCELLED:
        return AppTheme.errorColor;
      default:
        return AppTheme.textPrimary;
    }
  }

  Color _getPaymentCardColor(Payment payment) {
    if (payment.isRefund) {
      return AppTheme.errorColor.withOpacity(0.1);
    }
    switch (payment.status) {
      case PaymentStatus.COMPLETED:
        return AppTheme.successColor.withOpacity(0.1);
      case PaymentStatus.PENDING:
        return AppTheme.warningColor.withOpacity(0.1);
      case PaymentStatus.CANCELLED:
        return AppTheme.errorColor.withOpacity(0.1);
      default:
        return Colors.white;
    }
  }

  IconData _getPaymentStatusIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.COMPLETED:
        return Icons.check_circle;
      case PaymentStatus.PENDING:
        return Icons.pending;
      case PaymentStatus.CANCELLED:
        return Icons.cancel;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentStatusText(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.COMPLETED:
        return 'Đã hoàn thành';
      case PaymentStatus.PENDING:
        return 'Đang chờ';
      case PaymentStatus.CANCELLED:
        return 'Đã hủy';
      default:
        return '';
    }
  }

  void _processPayment() async {
    if (_isSplitPayment && !_canSplitPayment) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không đủ điều kiện để chia thanh toán'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final double paymentAmount =
        _existingPayments.isEmpty ? _total : _remainingAmount;

    if (paymentAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Số tiền thanh toán không hợp lệ'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Kiểm tra thanh toán lần đầu khi chia thanh toán
    if (_isSplitPayment && _existingPayments.isEmpty) {
      final double firstPaymentAmount = paymentAmount / _splitCount;
      if (firstPaymentAmount < _minFirstPayment) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Lần thanh toán đầu tiên phải tối thiểu ${_formatCurrency(_minFirstPayment)}đ'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
        return;
      }
    }

    // Xác nhận thanh toán
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận thanh toán'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Số tiền: ${_formatCurrency(paymentAmount)}đ'),
              Text('Phương thức: ${_getPaymentMethodLabel()}'),
              if (_isSplitPayment && _existingPayments.isEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text('Chia 2 lần:'),
                    Text(
                        '- Lần 1: ${_formatCurrency(paymentAmount / 2)}đ (Thanh toán ngay)'),
                    Text(
                        '- Lần 2: ${_formatCurrency(paymentAmount / 2)}đ (Thanh toán sau)'),
                  ],
                ),
              if (_noteController.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Ghi chú: ${_noteController.text}'),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      if (_isSplitPayment && _existingPayments.isEmpty) {
        // Xử lý thanh toán chia 2 lần
        final double splitAmount = paymentAmount / _splitCount;

        // Thanh toán lần đầu - COMPLETED
        final CreatePaymentDto createFirstPaymentDto = CreatePaymentDto(
          billId: widget.billId,
          total: splitAmount,
          method: _mapPaymentMethod(_selectedPaymentMethod),
          isRefund: false,
          status: PaymentStatus.COMPLETED,
          note: _noteController.text.isNotEmpty
              ? '${_noteController.text} (Lần 1/2)'
              : 'Thanh toán lần 1/2',
        );

        await PaymentService.createPayment(createFirstPaymentDto);

        // Tạo bản ghi cho lần thanh toán thứ 2 - PENDING
        final CreatePaymentDto createSecondPaymentDto = CreatePaymentDto(
          billId: widget.billId,
          total: splitAmount,
          method: _mapPaymentMethod(_selectedPaymentMethod),
          isRefund: false,
          status: PaymentStatus.PENDING,
          note: _noteController.text.isNotEmpty
              ? '${_noteController.text} (Lần 2/2 - Chờ thanh toán)'
              : 'Thanh toán lần 2/2 - Chờ thanh toán',
        );

        await PaymentService.createPayment(createSecondPaymentDto);
      } else {
        // Xử lý thanh toán một lần
        final CreatePaymentDto createPaymentDto = CreatePaymentDto(
          billId: widget.billId,
          total: paymentAmount,
          method: _mapPaymentMethod(_selectedPaymentMethod),
          isRefund: false,
          status: PaymentStatus.COMPLETED,
          note: _noteController.text,
        );

        await PaymentService.createPayment(createPaymentDto);
      }

      // Hiển thị thông báo thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thanh toán thành công!'),
          backgroundColor: AppTheme.successColor,
        ),
      );

      // Đợi người dùng thấy thông báo
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        widget.onPaymentSuccess?.call();

        // QUAN TRỌNG: Xử lý navigation để trở về danh sách hóa đơn
        _handleNavigationAfterPayment();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thanh toán thất bại: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

// Phương thức xử lý navigation sau khi thanh toán thành công
  void _handleNavigationAfterPayment() {
    // CÁCH 1: Thử pop 2 lần (cách đơn giản nhất)
    try {
      // Pop lần 1: thoát PaymentScreen, trở về màn hình chi tiết hóa đơn
      Navigator.of(context).pop();

      // Pop lần 2: thoát màn hình chi tiết hóa đơn, trở về danh sách hóa đơn
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Lỗi khi pop 2 lần: $e');
      _fallbackNavigation();
    }
  }

// Phương thức dự phòng khi cách 1 không hoạt động
  void _fallbackNavigation() {
    try {
      // CÁCH 2: Sử dụng popUntil để tìm route danh sách hóa đơn
      bool foundListScreen = false;
      Navigator.of(context).popUntil((route) {
        // Kiểm tra nếu route hiện tại là màn hình danh sách
        if (route.settings.name?.contains('list') == true ||
            route.settings.name?.contains('bill') == true ||
            route.settings.name?.contains('invoice') == true) {
          foundListScreen = true;
          return true;
        }
        return false;
      });

      // Nếu không tìm thấy màn hình danh sách, pop về màn hình đầu tiên
      if (!foundListScreen) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      print('Lỗi fallback navigation: $e');

      // CÁCH 3: Cuối cùng, pop về màn hình đầu tiên
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  PaymentMethod _mapPaymentMethod(String method) {
    switch (method) {
      case AppConstants.paymentCash:
        return PaymentMethod.CASH;
      case AppConstants.paymentCard:
        return PaymentMethod.CREDIT_CARD;
      case AppConstants.paymentTransfer:
        return PaymentMethod.BANK_TRANSFER;
      case 'e_wallet':
        return PaymentMethod.E_WALLET;
      default:
        return PaymentMethod.CASH;
    }
  }

  String _getPaymentMethodLabel([PaymentMethod? method]) {
    final PaymentMethod actualMethod =
        method ?? _mapPaymentMethod(_selectedPaymentMethod);
    switch (actualMethod) {
      case PaymentMethod.CASH:
        return 'Tiền mặt';
      case PaymentMethod.CREDIT_CARD:
        return 'Thẻ tín dụng';
      case PaymentMethod.BANK_TRANSFER:
        return 'Chuyển khoản';
      case PaymentMethod.E_WALLET:
        return 'Ví điện tử';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _discountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const InfoRow({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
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
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
