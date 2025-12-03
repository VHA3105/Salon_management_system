// lib/screens/cash/give_change_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cash_provider.dart';

class GiveChangeScreen extends StatefulWidget {
  const GiveChangeScreen({Key? key}) : super(key: key);

  @override
  State<GiveChangeScreen> createState() => _GiveChangeScreenState();
}

class _GiveChangeScreenState extends State<GiveChangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _customerController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thối tiền'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thông tin thối tiền',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số tiền thối *',
                  prefixText: '₫ ',
                  border: OutlineInputBorder(),
                  hintText: 'Nhập số tiền cần thối',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tiền';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Số tiền không hợp lệ';
                  }
                  if (double.parse(value) <= 0) return 'Số tiền phải lớn hơn 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customerController,
                decoration: const InputDecoration(
                  labelText: 'Tên khách hàng (tùy chọn)',
                  border: OutlineInputBorder(),
                  hintText: 'Nhập tên khách hàng',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Lý do thối tiền *',
                  border: OutlineInputBorder(),
                  hintText: 'Ví dụ: Thối tiền cho khách, tiền dư...',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập lý do';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitChange,
                  child: const Text('Xác nhận thối tiền'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitChange() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;
    final provider = Provider.of<CashProvider>(context, listen: false);

    provider.addTransaction(
      type: 'expense',
      category: 'change',
      amount: amount,
      customerName:
          _customerController.text.isNotEmpty ? _customerController.text : null,
      note: _reasonController.text,
    );

    // Hiển thị thông báo thành công
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thối ${_formatCurrency(amount)} thành công'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    // Quay lại màn hình trước
    Future.delayed(const Duration(milliseconds: 1500), () {
      Navigator.pop(context);
    });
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
}
