import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';

class ServiceFormScreen extends StatefulWidget {
  final Service? existingService; // Nếu có => là sửa, nếu null => thêm mới

  const ServiceFormScreen({Key? key, this.existingService}) : super(key: key);

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final s = widget.existingService;
    _nameController = TextEditingController(text: s?.name ?? '');
    _descriptionController = TextEditingController(text: s?.description ?? '');
    _priceController = TextEditingController(
      text: s != null ? s.price.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingService != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa dịch vụ' : 'Thêm dịch vụ mới'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên dịch vụ'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập tên dịch vụ' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Mô tả'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Giá (VNĐ)'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập giá' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final newService = Service(
                      id: widget.existingService?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      name: _nameController.text,
                      description: _descriptionController.text,
                      price: double.tryParse(_priceController.text) ?? 0,
                    );
                    Navigator.pop(context, newService);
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
