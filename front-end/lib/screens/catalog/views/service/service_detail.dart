import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_model.dart';

class ServiceDetailScreen extends StatefulWidget {
  final Service? service;

  const ServiceDetailScreen({super.key, this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _bufferController;
  List<Resource> _selectedResources = [];

  @override
  void initState() {
    super.initState();
    final s = widget.service;
    _nameController = TextEditingController(text: s?.name ?? '');
    _priceController = TextEditingController(text: s?.price.toString() ?? '');
    _bufferController =
        TextEditingController(text: s?.bufferTime.toString() ?? '');
    _selectedResources = List.from(s?.resources ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _bufferController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<ServiceProvider>();
      final newService = Service(
        id: widget.service?.id ?? DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text.trim(),
        price: double.tryParse(_priceController.text.trim()) ?? 0,
        bufferTime: int.tryParse(_bufferController.text.trim()) ?? 0,
        resources: _selectedResources,
      );

      if (widget.service == null) {
        provider.addService(newService);
      } else {
        provider.updateService(newService);
      }

      Navigator.pop(context);
    }
  }

  void _toggleResource(Resource r) {
    setState(() {
      if (_selectedResources.contains(r)) {
        _selectedResources.remove(r);
      } else {
        _selectedResources.add(r);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final resourceProvider = context.watch<ResourceProvider>();
    final allResources = resourceProvider.resources;

    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.service == null ? 'Thêm dịch vụ' : 'Chỉnh sửa dịch vụ'),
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
                    value == null || value.isEmpty ? 'Vui lòng nhập tên' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Giá (VNĐ)'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập giá dịch vụ' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bufferController,
                decoration:
                    const InputDecoration(labelText: 'Buffer Time (phút)'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập buffer time' : null,
              ),
              const SizedBox(height: 20),
              const Text('Chọn tài nguyên sử dụng:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...allResources.map((r) {
                final selected = _selectedResources.contains(r);
                return CheckboxListTile(
                  title: Text('${r.name} (${r.type})'),
                  value: selected,
                  onChanged: (_) => _toggleResource(r),
                );
              }).toList(),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Lưu dịch vụ'),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
