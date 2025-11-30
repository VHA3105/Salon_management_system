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

  const PaymentScreen({
    Key? key,
    required this.billId,
    required this.invoiceData,
    required this.initialTotal,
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
        .where((payment) => !payment.isRefund)
        .fold(0, (sum, payment) => sum + payment.total);
    return _total - paidAmount;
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
                                '${_formatCurrency(_existingPayments.where((p) => !p.isRefund).fold(0, (sum, p) => sum + p.total))}đ',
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

// Trong phần Existing Payments - thay thế đoạn code hiện tại bằng:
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
                            );
                          },
                          child: CustomCard(
                            color: payment.isRefund
                                ? AppTheme.errorColor.withOpacity(0.1)
                                : AppTheme.successColor.withOpacity(0.1),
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
                                                  : Icons.payment,
                                              size: 20,
                                              color: payment.isRefund
                                                  ? AppTheme.errorColor
                                                  : AppTheme.successColor,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${_getPaymentMethodLabel(payment.method)}${payment.isRefund ? ' (Hoàn tiền)' : ''}',
                                                style:
                                                    AppTheme.bodyLarge.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: payment.isRefund
                                                      ? AppTheme.errorColor
                                                      : AppTheme.successColor,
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
                                        if (payment.createdAt != null)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(
                                              _formatDate(payment.createdAt!),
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
                                      Icon(
                                        payment.isRefund
                                            ? Icons.arrow_back
                                            : Icons.arrow_forward,
                                        color: payment.isRefund
                                            ? AppTheme.errorColor
                                            : AppTheme.successColor,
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
                    }).toList(),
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
                                .where((p) => !p.isRefund)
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
                    CheckboxListTile(
                      value: _isSplitPayment,
                      onChanged: (value) {
                        setState(() {
                          _isSplitPayment = value!;
                        });
                      },
                      title: const Text('Chia thanh toán'),
                      subtitle: _isSplitPayment
                          ? Text('Chia thành $_splitCount lần')
                          : null,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    if (_isSplitPayment) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            const Text('Số lần: '),
                            const SizedBox(width: 16),
                            DropdownButton<int>(
                              value: _splitCount,
                              items: [2, 3, 4].map((count) {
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
                      const SizedBox(height: 16),
                    ],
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
                      text: _existingPayments.isEmpty
                          ? 'Xác nhận thanh toán'
                          : 'Thanh toán thêm',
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
                            Icon(Icons.check_circle,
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal ? AppTheme.headlineSmall : AppTheme.bodyLarge,
        ),
        Text(
          '${_formatCurrency(amount)}đ',
          style: isTotal
              ? AppTheme.headlineSmall.copyWith(
                  color: color ?? AppTheme.primaryColor,
                )
              : AppTheme.bodyLarge.copyWith(
                  color: color ?? AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
        ),
      ],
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

  void _processPayment() async {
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

    // Xác nhận thanh toán
    final confirm = await showDialog<bool>(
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
                Text(
                    'Chia $_splitCount lần: ${_formatCurrency(paymentAmount / _splitCount)}đ/lần'),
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
        // Xử lý thanh toán chia nhiều lần
        final double splitAmount = paymentAmount / _splitCount;
        for (int i = 0; i < _splitCount; i++) {
          final createPaymentDto = CreatePaymentDto(
            billId: widget.billId,
            total: splitAmount,
            method: _mapPaymentMethod(_selectedPaymentMethod),
            isRefund: false,
          );

          await PaymentService.createPayment(createPaymentDto);

          // Có thể thêm delay nhỏ giữa các lần thanh toán nếu cần
          if (i < _splitCount - 1) {
            await Future.delayed(const Duration(milliseconds: 500));
          }
        }
      } else {
        // Xử lý thanh toán một lần
        final createPaymentDto = CreatePaymentDto(
          billId: widget.billId,
          total: paymentAmount,
          method: _mapPaymentMethod(_selectedPaymentMethod),
          isRefund: false,
        );

        await PaymentService.createPayment(createPaymentDto);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thanh toán thành công!'),
          backgroundColor: AppTheme.successColor,
        ),
      );

      // Reload payments and update UI
      await _loadExistingPayments();

      // If bill is fully paid, navigate back after delay
      if (_remainingAmount <= 0) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context, true);
        }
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

class CustomerInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const CustomerInfoRow({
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
