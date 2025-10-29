import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';

import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/service_provider.dart';

class ServiceFormScreen extends StatefulWidget {
  final Service? service;
  const ServiceFormScreen({Key? key, this.service}) : super(key: key);

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _price;
  late int _bufferTime;

  @override
  void initState() {
    super.initState();
    _name = widget.service?.serviceName ?? '';
    _price = widget.service?.price ?? 0;
    _bufferTime = widget.service?.bufferTime ?? 10;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceProvider>(context, listen: false);
    final isEdit = widget.service != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Chỉnh sửa dịch vụ' : 'Thêm dịch vụ'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Tên dịch vụ'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập tên' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                initialValue: _price.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Giá (VNĐ)'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập giá' : null,
                onSaved: (value) => _price = double.parse(value!),
              ),
              TextFormField(
                initialValue: _bufferTime.toString(),
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Thời gian chờ (phút)'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Nhập thời gian' : null,
                onSaved: (value) => _bufferTime = int.parse(value!),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Lưu thay đổi' : 'Thêm mới'),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

                    final newService = Service(
                      serviceId: widget.service?.serviceId ?? 0,
                      serviceName: _name,
                      price: _price,
                      bufferTime: _bufferTime,
                    );

                    if (isEdit) {
                      provider.updateService(newService);
                    } else {
                      provider.addService(newService);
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
