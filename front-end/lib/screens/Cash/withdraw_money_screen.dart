// lib/screens/cash/withdraw_money_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cash_provider.dart';
import '../../utils/app_theme.dart';

class WithdrawMoneyScreen extends StatefulWidget {
  const WithdrawMoneyScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawMoneyScreen> createState() => _WithdrawMoneyScreenState();
}

class _WithdrawMoneyScreenState extends State<WithdrawMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  String _selectedCategory = 'operation_cost';
  String? _selectedEmployee;
  double _currentBalance = 0;

  final Map<String, String> _categories = {
    'operation_cost': 'Chi phí hoạt động',
    'salary': 'Chi lương nhân viên',
    'purchase': 'Mua hàng hóa',
    'investment': 'Đầu tư thiết bị',
    'other': 'Khác',
  };

  final List<String> _employees = [
    'Nguyễn Văn A - Nhân viên',
    'Trần Thị B - Kế toán',
    'Lê Văn C - Quản lý',
    'Phạm Thị D - Thu ngân',
  ];

  @override
  void initState() {
    super.initState();
    // Lấy số dư hiện tại (trong thực tế sẽ lấy từ provider)
    _currentBalance = 15250000; // Số dư mẫu
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rút tiền từ két'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thông tin số dư
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Số dư hiện tại',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'TRONG KÉT TIỀN',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        _formatCurrency(_currentBalance),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Thông tin rút tiền',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Số tiền rút
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Số tiền rút *',
                  prefixText: '₫ ',
                  border: const OutlineInputBorder(),
                  hintText: 'Nhập số tiền cần rút',
                  prefixIcon: const Icon(Icons.money_off),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calculate),
                    onPressed: _showQuickAmounts,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tiền';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Số tiền không hợp lệ';
                  }
                  final amount = double.parse(value);
                  if (amount <= 0) return 'Số tiền phải lớn hơn 0';
                  if (amount > _currentBalance) return 'Số dư không đủ';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Số tiền nhanh
              const Text(
                'Chọn nhanh:',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildQuickAmountButton('500,000'),
                  _buildQuickAmountButton('1,000,000'),
                  _buildQuickAmountButton('2,000,000'),
                  _buildQuickAmountButton('5,000,000'),
                ],
              ),
              const SizedBox(height: 16),

              // Danh mục chi
              const Text(
                'Danh mục chi:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Chọn danh mục',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng chọn danh mục';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Người nhận (nếu là chi lương)
              if (_selectedCategory == 'salary')
                DropdownButtonFormField<String>(
                  value: _selectedEmployee,
                  decoration: const InputDecoration(
                    labelText: 'Người nhận *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  hint: const Text('Chọn nhân viên'),
                  items: _employees.map((employee) {
                    return DropdownMenuItem(
                      value: employee,
                      child: Text(employee),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedEmployee = value;
                    });
                  },
                  validator: (value) {
                    if (_selectedCategory == 'salary' &&
                        (value == null || value.isEmpty)) {
                      return 'Vui lòng chọn người nhận';
                    }
                    return null;
                  },
                ),

              const SizedBox(height: 16),

              // Lý do
              TextFormField(
                controller: _reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Lý do/Ghi chú *',
                  border: OutlineInputBorder(),
                  hintText: 'Mô tả lý do rút tiền...',
                  prefixIcon: Icon(Icons.note),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập lý do';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Xác nhận thông tin
              if (_amountController.text.isNotEmpty &&
                  double.tryParse(_amountController.text) != null)
                Card(
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'XÁC NHẬN RÚT TIỀN:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildConfirmRow(
                            'Số tiền rút:',
                            _formatCurrency(
                                double.parse(_amountController.text))),
                        _buildConfirmRow(
                            'Danh mục:', _categories[_selectedCategory] ?? ''),
                        if (_selectedEmployee != null)
                          _buildConfirmRow('Người nhận:', _selectedEmployee!),
                        _buildConfirmRow(
                            'Số dư còn lại:',
                            _formatCurrency(_currentBalance -
                                double.parse(_amountController.text))),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 32),

              // Nút xác nhận
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _submitWithdrawal,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                      icon: const Icon(Icons.money_off, color: Colors.white),
                      label: const Text(
                        'XÁC NHẬN RÚT TIỀN',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAmountButton(String amount) {
    return OutlinedButton(
      onPressed: () {
        final cleanAmount = amount.replaceAll('.', '').replaceAll(',', '');
        _amountController.text = cleanAmount;
      },
      child: Text('$amountđ'),
    );
  }

  Widget _buildConfirmRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showQuickAmounts() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn số tiền nhanh:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: [
                _buildAmountTile('500,000'),
                _buildAmountTile('1,000,000'),
                _buildAmountTile('2,000,000'),
                _buildAmountTile('3,000,000'),
                _buildAmountTile('5,000,000'),
                _buildAmountTile('10,000,000'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountTile(String amount) {
    return Card(
      child: InkWell(
        onTap: () {
          final cleanAmount = amount.replaceAll('.', '').replaceAll(',', '');
          _amountController.text = cleanAmount;
          Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Text(
              '$amountđ',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submitWithdrawal() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;
    final provider = Provider.of<CashProvider>(context, listen: false);

    // Tạo note chi tiết
    String note =
        'Rút tiền - ${_categories[_selectedCategory]}: ${_reasonController.text}';
    if (_selectedCategory == 'salary' && _selectedEmployee != null) {
      note += ' - Người nhận: $_selectedEmployee';
    }

    provider.addTransaction(
      type: 'expense',
      category: 'withdraw',
      amount: amount,
      note: note,
    );

    // Hiển thị thông báo thành công
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✅ Đã rút tiền thành công'),
            const SizedBox(height: 4),
            Text('Số tiền: ${_formatCurrency(amount)}'),
            Text('Danh mục: ${_categories[_selectedCategory]}'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );

    // Quay lại màn hình trước
    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.pop(context);
    });
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )} đ';
  }
}
