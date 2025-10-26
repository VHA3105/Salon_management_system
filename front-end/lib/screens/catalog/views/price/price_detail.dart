import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/price_model.dart';
import 'package:management/screens/catalog/providers/price_provider.dart';

class PriceDetailScreen extends StatefulWidget {
  final String? priceId;
  const PriceDetailScreen({Key? key, this.priceId}) : super(key: key);

  @override
  State<PriceDetailScreen> createState() => _PriceDetailScreenState();
}

class _PriceDetailScreenState extends State<PriceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  bool _isEditMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.priceId != null) {
      final price = Provider.of<PriceProvider>(context, listen: false)
          .getById(widget.priceId!);
      if (price != null && price.id.isNotEmpty) {
        _nameController.text = price.name;
        _amountController.text = price.amount.toString();
        _descController.text = price.description ?? '';
      }
    } else {
      _isEditMode = true; // nếu là thêm mới thì bật edit luôn
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceProvider = Provider.of<PriceProvider>(context, listen: false);
    final isNew = widget.priceId == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'Thêm bảng giá' : 'Chi tiết bảng giá'),
        actions: [
          if (!isNew)
            IconButton(
              icon: Icon(_isEditMode ? Icons.visibility : Icons.edit),
              tooltip: _isEditMode ? 'Xem' : 'Chỉnh sửa',
              onPressed: () {
                setState(() {
                  _isEditMode = !_isEditMode;
                });
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên bảng giá'),
                enabled: _isEditMode,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập tên' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Giá tiền'),
                keyboardType: TextInputType.number,
                enabled: _isEditMode,
                validator: (value) =>
                    value == null || double.tryParse(value) == null
                        ? 'Nhập số hợp lệ'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                enabled: _isEditMode,
                maxLines: 3,
              ),
              const Spacer(),
              if (_isEditMode)
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Lưu'),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final price = Price(
                        id: widget.priceId ?? DateTime.now().toString(),
                        name: _nameController.text,
                        amount: double.parse(_amountController.text),
                        description: _descController.text,
                      );
                      if (isNew) {
                        priceProvider.addPrice(price);
                      } else {
                        priceProvider.updatePrice(price.id, price);
                      }
                      Navigator.pop(context);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
