import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/customers/models/customer_model.dart';
import 'package:management/screens/customers/providers/customer_provider.dart';

class CustomerDetailScreen extends StatefulWidget {
  final Customer? customer;
  const CustomerDetailScreen({super.key, this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _name;
  late String _phone;
  late String _source;
  late String _address;
  late String _healthNotes;
  late DateTime _date;

  final List<String> _sources = [
    'Facebook',
    'Zalo',
    'Website',
    'TikTok',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _name = c?.name ?? '';
    _phone = c?.phone ?? '';
    _source = c?.source ?? _sources.first;
    _address = c?.address ?? '';
    _healthNotes = c?.healthNotes ?? '';
    _date = c?.date ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomerProvider>(context, listen: false);
    final isEdit = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Chỉnh sửa khách hàng' : 'Thêm khách hàng'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên' : null,
                onSaved: (v) => _name = v!,
              ),
              TextFormField(
                initialValue: _phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (v) =>
                    v!.isEmpty ? 'Vui lòng nhập số điện thoại' : null,
                onSaved: (v) => _phone = v!,
              ),

              // 🔽 Nguồn khách hàng (Dropdown)
              DropdownButtonFormField<String>(
                value: _sources.contains(_source) ? _source : _sources.first,
                decoration:
                    const InputDecoration(labelText: 'Nguồn khách hàng'),
                items: _sources
                    .map((src) => DropdownMenuItem(
                          value: src,
                          child: Text(src),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _source = value ?? _sources.first;
                  });
                },
                onSaved: (v) => _source = v ?? _sources.first,
              ),

              TextFormField(
                initialValue: _address,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
                onSaved: (v) => _address = v ?? '',
              ),
              TextFormField(
                initialValue: _healthNotes,
                decoration:
                    const InputDecoration(labelText: 'Ghi chú sức khoẻ'),
                maxLines: 3,
                onSaved: (v) => _healthNotes = v ?? '',
              ),

              const SizedBox(height: 16),

              // 🗓 Ngày tạo (chỉ hiển thị, không sửa được)
              Row(
                children: [
                  const Text('Ngày tạo: ',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    '${_date.day}/${_date.month}/${_date.year}',
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

                    final newCustomer = Customer(
                      id: widget.customer?.id ??
                          DateTime.now().millisecondsSinceEpoch,
                      name: _name,
                      phone: _phone,
                      date: _date,
                      source: _source,
                      address: _address,
                      healthNotes: _healthNotes,
                    );

                    if (isEdit) {
                      provider.updateCustomer(newCustomer);
                    } else {
                      provider.addCustomer(newCustomer);
                    }

                    Navigator.pop(context);
                  }
                },
                child: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
