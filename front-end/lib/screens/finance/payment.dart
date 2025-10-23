import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({Key? key}) : super(key: key);

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = AppConstants.paymentCash;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isSplitPayment = false;
  int _splitCount = 2;

  // Mock invoice data
  final Map<String, dynamic> _invoiceData = {
    'invoiceNumber': 'INV-2025-001',
    'customerName': 'Nguyễn Văn A',
    'customerPhone': '0901234567',
    'services': [
      {
        'name': 'Haircut & Styling',
        'price': 500000,
        'specialist': 'Ms. Sarah',
      },
      {
        'name': 'Facial Treatment',
        'price': 800000,
        'specialist': 'Ms. Johnson',
      },
    ],
    'products': [
      {
        'name': 'Hair Care Product',
        'price': 300000,
        'quantity': 2,
      },
    ],
    'date': '18/10/2025',
    'time': '14:30',
  };

  double get _subtotal {
    double servicesTotal = 0;
    for (var service in _invoiceData['services']) {
      servicesTotal += service['price'];
    }

    double productsTotal = 0;
    for (var product in _invoiceData['products']) {
      productsTotal += product['price'] * product['quantity'];
    }

    return servicesTotal + productsTotal;
  }

  double get _discount {
    return double.tryParse(_discountController.text) ?? 0;
  }

  double get _total {
    return _subtotal - _discount;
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
          'Thanh toán',
          style: TextStyle(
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
                        _invoiceData['invoiceNumber'],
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
                    value: _invoiceData['customerName'],
                    icon: Icons.person_outline,
                  ),
                  InfoRow(
                    label: 'Số điện thoại',
                    value: _invoiceData['customerPhone'],
                    icon: Icons.phone_outlined,
                  ),
                  InfoRow(
                    label: 'Ngày',
                    value: '${_invoiceData['date']} - ${_invoiceData['time']}',
                    icon: Icons.calendar_today,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Services
            const Text(
              'Dịch vụ',
              style: AppTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            ...(_invoiceData['services'] as List).map((service) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CustomCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service['name'],
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'KTV: ${service['specialist']}',
                              style: AppTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${_formatCurrency(service['price'])}đ',
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            const SizedBox(height: 16),

            // Products
            if ((_invoiceData['products'] as List).isNotEmpty) ...[
              const Text(
                'Sản phẩm',
                style: AppTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              ...(_invoiceData['products'] as List).map((product) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CustomCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'],
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'SL: ${product['quantity']}',
                                style: AppTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_formatCurrency(product['price'] * product['quantity'])}đ',
                          style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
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
                  _buildSummaryRow('Tạm tính', _subtotal),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Giảm giá', -_discount,
                      color: AppTheme.errorColor),
                  const Divider(height: 24),
                  _buildSummaryRow('Tổng cộng', _total, isTotal: true),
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
            ),
            _buildPaymentMethodOption(
              AppConstants.paymentCard,
              'Thẻ',
              Icons.credit_card,
            ),
            _buildPaymentMethodOption(
              AppConstants.paymentTransfer,
              'Chuyển khoản',
              Icons.account_balance,
            ),
            const SizedBox(height: 16),

            // Split Payment Option
            CheckboxListTile(
              value: _isSplitPayment,
              onChanged: (value) {
                setState(() {
                  _isSplitPayment = value!;
                });
              },
              title: const Text('Chia thanh toán'),
              subtitle:
                  _isSplitPayment ? Text('Chia thành $_splitCount lần') : null,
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
            ],

            const SizedBox(height: 16),

            // Note
            CustomTextField(
              controller: _noteController,
              labelText: 'Ghi chú',
              hintText: 'Nhập ghi chú (nếu có)',
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Payment Button
            CustomButton(
              text: 'Xác nhận thanh toán',
              icon: Icons.check_circle,
              onPressed: () {
                _processPayment();
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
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

  Widget _buildPaymentMethodOption(String method, String label, IconData icon) {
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

  void _processPayment() {
    if (_total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Số tiền thanh toán không hợp lệ'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận thanh toán'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tổng tiền: ${_formatCurrency(_total)}đ'),
              Text('Phương thức: ${_getPaymentMethodLabel()}'),
              if (_isSplitPayment)
                Text(
                    'Chia $_splitCount lần: ${_formatCurrency(_total / _splitCount)}đ/lần'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _completePayment();
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }

  String _getPaymentMethodLabel() {
    switch (_selectedPaymentMethod) {
      case AppConstants.paymentCash:
        return 'Tiền mặt';
      case AppConstants.paymentCard:
        return 'Thẻ';
      case AppConstants.paymentTransfer:
        return 'Chuyển khoản';
      default:
        return '';
    }
  }

  void _completePayment() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thanh toán thành công!'),
        backgroundColor: AppTheme.successColor,
      ),
    );

    // Navigate back or to receipt screen
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _discountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
