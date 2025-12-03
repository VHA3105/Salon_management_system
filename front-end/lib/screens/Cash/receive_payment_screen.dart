// lib/screens/cash/receive_payment_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cash_provider.dart';
import '../../utils/app_theme.dart';

class ReceivePaymentScreen extends StatefulWidget {
  const ReceivePaymentScreen({Key? key}) : super(key: key);

  @override
  State<ReceivePaymentScreen> createState() => _ReceivePaymentScreenState();
}

class _ReceivePaymentScreenState extends State<ReceivePaymentScreen> {
  int _selectedOption = 0;
  final _formKey = GlobalKey<FormState>();

  // Các controller
  final _billIdController = TextEditingController();
  final _customerController = TextEditingController();
  final _searchServiceController = TextEditingController();
  final _selectedServicesController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _amountToPayController = TextEditingController();
  final _cashReceivedController = TextEditingController();
  final _changeAmountController = TextEditingController();
  final _noteController = TextEditingController();

  String _paymentMethod = 'cash';
  String _searchQuery = '';
  bool _showQRCode = false;
  bool _showChangeForm = false;
  Map<String, dynamic>? _selectedBill;
  bool _showCashPaymentForm = false;

  final List<String> _allServices = [
    'Cắt tóc nam - 150,000đ',
    'Cắt tóc nữ - 200,000đ',
    'Nhuộm tóc - 500,000đ',
    'Uốn tóc - 600,000đ',
    'Spa mặt - 450,000đ',
    'Massage body - 400,000đ',
    'Chăm sóc da mặt - 350,000đ',
    'Gội đầu dưỡng sinh - 120,000đ',
    'Tẩy tế bào chết - 250,000đ',
    'Đắp mặt nạ - 180,000đ',
    'Cạo mặt - 100,000đ',
    'Cắt tỉa tóc - 80,000đ',
  ];

  List<String> _filteredServices = [];
  final List<String> _selectedServices = [];
  final List<double> _selectedServicePrices = [];

  double _totalAmount = 0;
  double _discount = 0;
  double _amountToPay = 0;
  double _cashReceived = 0;
  double _changeAmount = 0;

  // Danh sách hóa đơn mẫu
  final List<Map<String, dynamic>> _sampleBills = [
    {
      'id': 'HD001',
      'customerName': 'Nguyễn Văn A',
      'amount': 750000,
      'status': 'pending',
      'services': ['Cắt tạo kiểu', 'Gội đầu'],
      'date': '2024-01-20',
    },
    {
      'id': 'HD002',
      'customerName': 'Trần Thị B',
      'amount': 1200000,
      'status': 'pending',
      'services': ['Spa mặt', 'Massage body'],
      'date': '2024-01-20',
    },
    {
      'id': 'HD003',
      'customerName': 'Lê Văn C',
      'amount': 500000,
      'status': 'pending',
      'services': ['Nhuộm tóc'],
      'date': '2024-01-19',
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredServices = _allServices;
    _discountController.addListener(_calculateAmountToPay);
    _totalAmountController.addListener(_calculateAmountToPay);
    _searchServiceController.addListener(_filterServices);
    _cashReceivedController.addListener(_calculateChange);
  }

  @override
  void dispose() {
    _discountController.dispose();
    _totalAmountController.dispose();
    _searchServiceController.dispose();
    _cashReceivedController.dispose();
    super.dispose();
  }

  void _filterServices() {
    setState(() {
      _searchQuery = _searchServiceController.text.toLowerCase();
      if (_searchQuery.isEmpty) {
        _filteredServices = _allServices;
      } else {
        _filteredServices = _allServices
            .where((service) => service.toLowerCase().contains(_searchQuery))
            .toList();
      }
    });
  }

  void _calculateAmountToPay() {
    final total = double.tryParse(_totalAmountController.text) ?? 0;
    final discount = double.tryParse(_discountController.text) ?? 0;

    _totalAmount = total;
    _discount = discount;
    _amountToPay = total - discount;

    if (_amountToPay < 0) _amountToPay = 0;

    _amountToPayController.text = _amountToPay.toStringAsFixed(0);
    setState(() {});
  }

  void _calculateChange() {
    final received = double.tryParse(_cashReceivedController.text) ?? 0;
    _cashReceived = received;

    if (received >= _amountToPay && _amountToPay > 0) {
      _changeAmount = received - _amountToPay;
      _changeAmountController.text = _changeAmount.toStringAsFixed(0);
    } else {
      _changeAmount = 0;
      _changeAmountController.text = '0';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Nếu đang xử lý thanh toán hóa đơn có sẵn
    if (_selectedOption == 0 && _selectedBill != null && _showCashPaymentForm) {
      return _buildBillCashPaymentForm();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thu tiền thanh toán'),
        leading: _selectedOption == 0 &&
                _selectedBill != null &&
                !_showCashPaymentForm
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _selectedBill = null;
                  });
                },
              )
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Chỉ hiển thị chọn phương án khi chưa chọn hóa đơn
            if (_selectedOption == 0 && _selectedBill == null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chọn phương án thanh toán:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment<int>(
                        value: 0,
                        label: Text('Hóa đơn có sẵn'),
                        icon: Icon(Icons.receipt),
                      ),
                      ButtonSegment<int>(
                        value: 1,
                        label: Text('Thanh toán mới'),
                        icon: Icon(Icons.add_circle),
                      ),
                    ],
                    selected: {_selectedOption},
                    onSelectionChanged: (Set<int> newSelection) {
                      setState(() {
                        _selectedOption = newSelection.first;
                        _clearForm();
                        _selectedBill = null;
                        _showCashPaymentForm = false;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),

            // Form theo phương án đã chọn
            if (_selectedOption == 0 && _selectedBill == null)
              _buildBillSelectionForm(),
            if (_selectedOption == 0 &&
                _selectedBill != null &&
                !_showCashPaymentForm)
              _buildBillDetailForm(),
            if (_selectedOption == 1) _buildNewPaymentForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildBillSelectionForm() {
    final pendingBills =
        _sampleBills.where((bill) => bill['status'] == 'pending').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn hóa đơn cần thanh toán:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        if (pendingBills.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Không có hóa đơn nào chờ thanh toán',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
          )
        else
          ...pendingBills.map((bill) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.receipt, color: Colors.blue),
                title: Text(
                  'Hóa đơn #${bill['id']}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Khách hàng: ${bill['customerName']}'),
                    Text('Tổng tiền: ${_formatCurrency(bill['amount'])}'),
                    if (bill['services'] != null &&
                        (bill['services'] as List).isNotEmpty)
                      Text(
                        'Dịch vụ: ${(bill['services'] as List).join(', ')}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  setState(() {
                    _selectedBill = bill;
                    // Set giá trị cho form thanh toán
                    _amountToPay = (bill['amount'] as num).toDouble();
                    _amountToPayController.text =
                        _amountToPay.toStringAsFixed(0);
                    _customerController.text = bill['customerName'];
                    _billIdController.text = bill['id'];
                  });
                },
              ),
            );
          }),
      ],
    );
  }

  Widget _buildBillDetailForm() {
    if (_selectedBill == null) return const SizedBox();

    final bill = _selectedBill!;
    final billAmount = (bill['amount'] as num).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'HÓA ĐƠN #${bill['id']}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Khách hàng:', bill['customerName']),
                _buildDetailRow('Ngày tạo:', bill['date']),
                _buildDetailRow('Trạng thái:', 'Chờ thanh toán'),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  'CHI TIẾT DỊCH VỤ:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                ...(bill['services'] as List)
                    .map((service) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '• $service',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                              Text(
                                _estimateServicePrice(service),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ))
                    ,
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _buildDetailRow(
                  'Số tiền thanh toán:',
                  _formatCurrency(billAmount),
                  isBold: true,
                  color: Colors.green,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Chỉ hiển thị nút thanh toán tiền mặt
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _showCashPaymentForm = true;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.money, color: Colors.white, size: 28),
            label: const Text(
              'THANH TOÁN TIỀN MẶT',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Nút quay lại
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedBill = null;
              });
            },
            child: const Text('Quay lại danh sách'),
          ),
        ),
      ],
    );
  }

  Widget _buildBillCashPaymentForm() {
    if (_selectedBill == null) return const SizedBox();

    final bill = _selectedBill!;
    final billAmount = (bill['amount'] as num).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán tiền mặt'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              _showCashPaymentForm = false;
              _cashReceivedController.clear();
              _changeAmountController.clear();
            });
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin hóa đơn:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow('Mã hóa đơn:', bill['id']),
                      _buildDetailRow('Khách hàng:', bill['customerName']),
                      const Divider(),
                      const SizedBox(height: 8),
                      _buildDetailRow(
                        'Số tiền thanh toán:',
                        _formatCurrency(billAmount),
                        isBold: true,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Nhập số tiền khách đưa:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _cashReceivedController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số tiền khách đưa *',
                  prefixText: '₫ ',
                  border: OutlineInputBorder(),
                  hintText: 'Nhập số tiền khách đưa',
                  prefixIcon: Icon(Icons.money),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tiền';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Số tiền không hợp lệ';
                  }
                  final received = double.parse(value);
                  if (received < billAmount) return 'Số tiền không đủ';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              if (_cashReceived > 0 && _changeAmount > 0)
                Card(
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info,
                                color: Colors.orange, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CẦN THỐI LẠI CHO KHÁCH',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Số tiền thối: ${_formatCurrency(_changeAmount)}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Tóm tắt thanh toán
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TÓM TẮT THANH TOÁN',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSummaryRow(
                          'Số tiền phải trả:', _formatCurrency(billAmount)),
                      _buildSummaryRow(
                          'Khách đưa:', _formatCurrency(_cashReceived)),
                      _buildSummaryRow(
                        'Tiền thối:',
                        _formatCurrency(_changeAmount),
                        textColor:
                            _changeAmount > 0 ? Colors.orange : Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      _buildSummaryRow(
                        'Kết quả:',
                        _changeAmount > 0
                            ? 'Thối ${_formatCurrency(_changeAmount)}'
                            : 'Vừa đủ',
                        isTotal: true,
                        textColor:
                            _changeAmount > 0 ? Colors.orange : Colors.green,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Nút xác nhận thanh toán
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (_cashReceived < billAmount) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Số tiền khách đưa không đủ để thanh toán'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      _processBillPayment(bill, _changeAmount);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle,
                      color: Colors.white, size: 28),
                  label: const Text(
                    'XÁC NHẬN THANH TOÁN',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewPaymentForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin thanh toán mới:',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // 1. Mã hóa đơn
          TextFormField(
            controller: _billIdController,
            decoration: const InputDecoration(
              labelText: 'Mã hóa đơn',
              border: OutlineInputBorder(),
              hintText: 'HD001, HD002...',
              prefixIcon: Icon(Icons.receipt),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Tên khách hàng
          TextFormField(
            controller: _customerController,
            decoration: const InputDecoration(
              labelText: 'Tên khách hàng *',
              border: OutlineInputBorder(),
              hintText: 'Nhập tên khách hàng',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập tên khách hàng';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // 3. Tìm kiếm dịch vụ
          TextFormField(
            controller: _searchServiceController,
            decoration: const InputDecoration(
              labelText: 'Tìm kiếm dịch vụ/sản phẩm',
              border: OutlineInputBorder(),
              hintText: 'Nhập tên dịch vụ cần tìm...',
              prefixIcon: Icon(Icons.search),
              suffixIcon: Icon(Icons.filter_list),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Danh sách dịch vụ có thể chọn
          Container(
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _filteredServices.isEmpty
                ? const Center(
                    child: Text(
                      'Không tìm thấy dịch vụ nào',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _filteredServices.length,
                    itemBuilder: (context, index) {
                      final service = _filteredServices[index];
                      final isSelected = _selectedServices.contains(service);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.1)
                            : null,
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.check_circle,
                            color: isSelected ? Colors.green : Colors.grey[300],
                          ),
                          title: Text(
                            service,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              isSelected ? Icons.remove : Icons.add,
                              color: isSelected
                                  ? Colors.red
                                  : AppTheme.primaryColor,
                            ),
                            onPressed: () => _toggleServiceSelection(service),
                          ),
                          onTap: () => _toggleServiceSelection(service),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 12),

          // 5. Danh sách dịch vụ đã chọn
          if (_selectedServices.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dịch vụ đã chọn:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _selectedServices.map((service) {
                    return Chip(
                      label: Text(service),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _removeService(service),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
            ),

          // 6. Tổng tiền
          TextFormField(
            controller: _totalAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Tổng tiền *',
              prefixText: '₫ ',
              border: OutlineInputBorder(),
              hintText: 'Nhập tổng tiền',
              prefixIcon: Icon(Icons.attach_money),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập tổng tiền';
              }
              if (double.tryParse(value) == null) return 'Số tiền không hợp lệ';
              if (double.parse(value) <= 0) return 'Số tiền phải lớn hơn 0';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // 7. Giảm giá
          TextFormField(
            controller: _discountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Giảm giá',
              prefixText: '₫ ',
              border: OutlineInputBorder(),
              hintText: 'Nhập số tiền giảm giá',
              prefixIcon: Icon(Icons.discount),
            ),
          ),
          const SizedBox(height: 16),

          // 8. Phải trả (tự động tính)
          TextFormField(
            controller: _amountToPayController,
            readOnly: true,
            decoration: InputDecoration(
              labelText: 'Số tiền phải trả',
              prefixText: '₫ ',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.payment),
              filled: true,
              fillColor: _amountToPay > 0 ? Colors.green[50] : Colors.grey[100],
            ),
            style: TextStyle(
              color: _amountToPay > 0 ? Colors.green[800] : Colors.grey[600],
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // 9. Hình thức thanh toán
          const Text(
            'Hình thức thanh toán:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildPaymentMethodChip('Tiền mặt', Icons.money, 'cash'),
              _buildPaymentMethodChip(
                  'Chuyển khoản', Icons.account_balance, 'transfer'),
              _buildPaymentMethodChip('Thẻ', Icons.credit_card, 'card'),
              _buildPaymentMethodChip('Momo', Icons.phone_android, 'momo'),
            ],
          ),
          const SizedBox(height: 16),

          // 10. Form thối tiền (nếu chọn tiền mặt)
          if (_paymentMethod == 'cash' && _amountToPay > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const Text(
                  'Thông tin thối tiền:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Số tiền phải trả:',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                    Text(
                      _formatCurrency(_amountToPay),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cashReceivedController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Số tiền khách đưa *',
                    prefixText: '₫ ',
                    border: OutlineInputBorder(),
                    hintText: 'Nhập số tiền khách đưa',
                    prefixIcon: Icon(Icons.money),
                  ),
                  validator: _paymentMethod == 'cash'
                      ? (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập số tiền';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Số tiền không hợp lệ';
                          }
                          final received = double.parse(value);
                          if (received < _amountToPay) {
                            return 'Số tiền không đủ';
                          }
                          return null;
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                if (_cashReceived > 0)
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Tiền thối lại:',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          Text(
                            _formatCurrency(_changeAmount),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _changeAmount > 0
                                  ? Colors.orange
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_changeAmount > 0)
                        Card(
                          color: Colors.orange[50],
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(Icons.info, color: Colors.orange),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Cần thối lại ${_formatCurrency(_changeAmount)} cho khách',
                                    style:
                                        const TextStyle(color: Colors.orange),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
              ],
            ),

          // 11. QR Code (nếu chọn chuyển khoản/momo)
          if ((_paymentMethod == 'transfer' || _paymentMethod == 'momo') &&
              _amountToPay > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const Text(
                  'Quét mã QR để thanh toán:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showQRCode = !_showQRCode;
                    });
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                _showQRCode
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _showQRCode ? 'Ẩn mã QR' : 'Hiện mã QR',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          if (_showQRCode)
                            Column(
                              children: [
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      // QR Code tượng trưng
                                      Container(
                                        width: 200,
                                        height: 200,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Colors.black, width: 2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.qr_code,
                                                  size: 80,
                                                  color: Colors.black),
                                              SizedBox(height: 8),
                                              Text(
                                                'Mã QR thanh toán',
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Text(
                                                'Quét mã để thanh toán',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      Text(
                                        'Số tiền: ${_formatCurrency(_amountToPay)}',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      Text(
                                        _paymentMethod == 'transfer'
                                            ? 'Ngân hàng: VCB - 123456789'
                                            : 'Momo: 0987654321',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(height: 4),

                                      Text(
                                        'Nội dung: TT ${DateTime.now().day}/${DateTime.now().month}',
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),

          // 12. Ghi chú
          TextFormField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ghi chú (tùy chọn)',
              border: OutlineInputBorder(),
              hintText: 'Ghi chú thêm về thanh toán...',
              prefixIcon: Icon(Icons.note),
            ),
          ),
          const SizedBox(height: 32),

          // Tóm tắt thanh toán
          if (_amountToPay > 0)
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tóm tắt thanh toán:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildSummaryRow(
                        'Tổng tiền:', _formatCurrency(_totalAmount)),
                    _buildSummaryRow(
                        'Giảm giá:', '-${_formatCurrency(_discount)}'),
                    const Divider(),
                    _buildSummaryRow(
                      'Phải trả:',
                      _formatCurrency(_amountToPay),
                      isTotal: true,
                    ),
                    _buildSummaryRow(
                      'Hình thức:',
                      _getPaymentMethodLabel(_paymentMethod),
                    ),
                    if (_paymentMethod == 'cash' && _cashReceived > 0)
                      Column(
                        children: [
                          _buildSummaryRow(
                              'Khách đưa:', _formatCurrency(_cashReceived)),
                          _buildSummaryRow(
                            'Tiền thối:',
                            _formatCurrency(_changeAmount),
                            textColor:
                                _changeAmount > 0 ? Colors.orange : Colors.grey,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Nút xác nhận
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _submitNewPayment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: _amountToPay > 0 &&
                            (_paymentMethod != 'cash' ||
                                (_paymentMethod == 'cash' &&
                                    _cashReceived >= _amountToPay))
                        ? AppTheme.primaryColor
                        : Colors.grey[400],
                  ),
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  label: const Text(
                    'Xác nhận thu tiền',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _toggleServiceSelection(String service) {
    setState(() {
      if (_selectedServices.contains(service)) {
        _selectedServices.remove(service);
      } else {
        _selectedServices.add(service);
      }
      _updateTotalAmount();
    });
  }

  void _removeService(String service) {
    setState(() {
      _selectedServices.remove(service);
      _updateTotalAmount();
    });
  }

  void _updateTotalAmount() {
    // Tính tổng tiền dựa trên dịch vụ đã chọn
    double total = 0;
    for (var service in _selectedServices) {
      // Trích xuất giá từ chuỗi (ví dụ: "Cắt tóc nam - 150,000đ")
      final priceMatch = RegExp(r'(\d[\d.,]*)').firstMatch(service);
      if (priceMatch != null) {
        final priceStr =
            priceMatch.group(0)!.replaceAll('.', '').replaceAll(',', '');
        final price = double.tryParse(priceStr) ?? 0;
        total += price;
      }
    }

    _totalAmountController.text = total.toStringAsFixed(0);
    _calculateAmountToPay();
  }

  Widget _buildPaymentMethodChip(String label, IconData icon, String value) {
    final isSelected = _paymentMethod == value;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _paymentMethod = value;
          _showQRCode = false;
        });
      },
      selectedColor: AppTheme.primaryColor,
      backgroundColor: Colors.grey[200],
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isTotal = false, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: textColor ?? (isTotal ? Colors.green[800] : Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _estimateServicePrice(String service) {
    // Ước tính giá dịch vụ
    if (service.contains('Cắt')) return '150,000đ';
    if (service.contains('Gội')) return '120,000đ';
    if (service.contains('Spa')) return '450,000đ';
    if (service.contains('Massage')) return '400,000đ';
    if (service.contains('Nhuộm')) return '500,000đ';
    return '300,000đ';
  }

  void _processBillPayment(Map<String, dynamic> bill, double changeAmount) {
    final provider = Provider.of<CashProvider>(context, listen: false);
    final billAmount = (bill['amount'] as num).toDouble();

    // Tạo giao dịch thanh toán
    provider.addTransaction(
      type: 'income',
      category: 'payment',
      amount: billAmount,
      billId: bill['id'],
      customerName: bill['customerName'],
      note: 'Thanh toán hóa đơn #${bill['id']}',
    );

    // Nếu có thối tiền, tạo giao dịch thối tiền
    if (changeAmount > 0) {
      provider.addTransaction(
        type: 'expense',
        category: 'change',
        amount: changeAmount,
        customerName: bill['customerName'],
        note: 'Thối tiền cho hóa đơn #${bill['id']}',
      );
    }

    // Cập nhật trạng thái hóa đơn
    final index = _sampleBills.indexWhere((b) => b['id'] == bill['id']);
    if (index != -1) {
      _sampleBills[index]['status'] = 'paid';
    }

    // Hiển thị thông báo thành công
    String successMessage =
        '✅ Đã thanh toán hóa đơn #${bill['id']} thành công\n';
    successMessage += 'Số tiền: ${_formatCurrency(billAmount)}\n';
    successMessage += 'Khách hàng: ${bill['customerName']}';

    if (changeAmount > 0) {
      successMessage += '\nTiền thối: ${_formatCurrency(changeAmount)}';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(successMessage),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Quay lại màn hình chính
    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.pop(context);
    });
  }

  void _submitNewPayment() {
    if (!_formKey.currentState!.validate()) return;

    if (_paymentMethod == 'cash' && _cashReceived < _amountToPay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Số tiền khách đưa không đủ để thanh toán'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<CashProvider>(context, listen: false);
    final note = _buildPaymentNote();

    provider.addTransaction(
      type: 'income',
      category: 'payment',
      amount: _amountToPay,
      billId: _billIdController.text.isNotEmpty ? _billIdController.text : null,
      customerName: _customerController.text,
      note: note,
    );

    // Nếu thanh toán tiền mặt và có thối tiền, tạo thêm giao dịch thối tiền
    if (_paymentMethod == 'cash' && _changeAmount > 0) {
      provider.addTransaction(
        type: 'expense',
        category: 'change',
        amount: _changeAmount,
        customerName: _customerController.text,
        note: 'Thối tiền cho thanh toán',
      );
    }

    // Hiển thị thông báo thành công
    String successMessage =
        '✅ Đã thu ${_formatCurrency(_amountToPay)} thành công\n';
    successMessage += 'KH: ${_customerController.text}\n';
    successMessage += 'PTTT: ${_getPaymentMethodLabel(_paymentMethod)}';

    if (_paymentMethod == 'cash' && _changeAmount > 0) {
      successMessage += '\nTiền thối: ${_formatCurrency(_changeAmount)}';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(successMessage),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.pop(context);
    });
  }

  String _buildPaymentNote() {
    final List<String> parts = [];

    if (_billIdController.text.isNotEmpty) {
      parts.add('HĐ: ${_billIdController.text}');
    }

    if (_selectedServices.isNotEmpty) {
      parts.add('DV: ${_selectedServices.join(", ")}');
    }

    if (_discount > 0) {
      parts.add('Giảm: ${_formatCurrency(_discount)}');
    }

    parts.add('PTTT: ${_getPaymentMethodLabel(_paymentMethod)}');

    if (_paymentMethod == 'cash' && _changeAmount > 0) {
      parts.add('Thối: ${_formatCurrency(_changeAmount)}');
    }

    if (_noteController.text.isNotEmpty) {
      parts.add(_noteController.text);
    }

    return parts.join(' | ');
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Tiền mặt';
      case 'transfer':
        return 'Chuyển khoản';
      case 'card':
        return 'Thẻ';
      case 'momo':
        return 'Momo';
      default:
        return 'Tiền mặt';
    }
  }

  String _formatCurrency(dynamic amount) {
    final numValue = amount is num
        ? amount
        : (amount is String ? double.tryParse(amount) ?? 0 : 0);
    return '${numValue.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )} đ';
  }

  void _clearForm() {
    _billIdController.clear();
    _customerController.clear();
    _searchServiceController.clear();
    _selectedServicesController.clear();
    _totalAmountController.clear();
    _discountController.clear();
    _amountToPayController.clear();
    _cashReceivedController.clear();
    _changeAmountController.clear();
    _noteController.clear();
    _selectedServices.clear();
    _paymentMethod = 'cash';
    _showQRCode = false;
    _showChangeForm = false;
    _selectedBill = null;
    _showCashPaymentForm = false;
    _totalAmount = 0;
    _discount = 0;
    _amountToPay = 0;
    _cashReceived = 0;
    _changeAmount = 0;
    setState(() {});
  }

  void _showBillDetail(Map<String, dynamic> bill) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chi tiết hóa đơn #${bill['id']}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Khách hàng:', bill['customerName']),
              _buildDetailRow('Ngày tạo:', bill['date']),
              _buildDetailRow('Tổng tiền:', _formatCurrency(bill['amount'])),
              const SizedBox(height: 12),
              const Text('Dịch vụ:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              ...(bill['services'] as List)
                  .map((service) => Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: Text('• $service'),
                      ))
                  ,
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processBillPayment(bill, 0);
            },
            child: const Text('Thanh toán'),
          ),
        ],
      ),
    );
  }
}
