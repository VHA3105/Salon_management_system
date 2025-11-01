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
        title: Text(
          isEdit ? 'Chỉnh sửa khách hàng' : 'Thêm khách hàng',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.deepPurple,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildFormField(
                      initialValue: _name,
                      label: 'Họ và tên',
                      icon: Icons.person_outline,
                      validator: (v) => v!.isEmpty ? 'Vui lòng nhập tên' : null,
                      onSaved: (v) => _name = v!,
                    ),
                    const SizedBox(height: 16),
                    _buildFormField(
                      initialValue: _phone,
                      label: 'Số điện thoại',
                      icon: Icons.phone_iphone_outlined,
                      validator: (v) =>
                          v!.isEmpty ? 'Vui lòng nhập số điện thoại' : null,
                      onSaved: (v) => _phone = v!,
                    ),
                    const SizedBox(height: 16),

                    // 🔽 Nguồn khách hàng (Dropdown)
                    _buildDropdownField(),
                    const SizedBox(height: 16),

                    _buildFormField(
                      initialValue: _address,
                      label: 'Địa chỉ',
                      icon: Icons.location_on_outlined,
                      onSaved: (v) => _address = v ?? '',
                    ),
                    const SizedBox(height: 16),

                    _buildMultilineFormField(),
                    const SizedBox(height: 20),

                    // 🗓 Ngày tạo (chỉ hiển thị, không sửa được)
                    _buildDateDisplay(),
                    const SizedBox(height: 30),

                    _buildActionButton(isEdit, provider),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required String initialValue,
    required String label,
    required IconData icon,
    String? Function(String?)? validator, // ← BỎ required
    required void Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.deepPurple),
        prefixIcon: Icon(icon, color: Colors.deepPurple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
      onSaved: onSaved,
    );
  }

  Widget _buildMultilineFormField() {
    return TextFormField(
      initialValue: _healthNotes,
      decoration: InputDecoration(
        labelText: 'Ghi chú sức khoẻ',
        labelStyle: const TextStyle(color: Colors.deepPurple),
        prefixIcon: const Icon(Icons.notes_outlined, color: Colors.deepPurple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      maxLines: 3,
      onSaved: (v) => _healthNotes = v ?? '',
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: _sources.contains(_source) ? _source : _sources.first,
      decoration: InputDecoration(
        labelText: 'Nguồn khách hàng',
        labelStyle: const TextStyle(color: Colors.deepPurple),
        prefixIcon: const Icon(Icons.source_outlined, color: Colors.deepPurple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      dropdownColor: Colors.white,
      icon: const Icon(Icons.arrow_drop_down, color: Colors.deepPurple),
      items: _sources
          .map((src) => DropdownMenuItem(
                value: src,
                child: Text(
                  src,
                  style: const TextStyle(fontSize: 16),
                ),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          _source = value ?? _sources.first;
        });
      },
      onSaved: (v) => _source = v ?? _sources.first,
    );
  }

  Widget _buildDateDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined,
              color: Colors.deepPurple, size: 20),
          const SizedBox(width: 12),
          const Text(
            'Ngày tạo: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_date.day}/${_date.month}/${_date.year}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(bool isEdit, CustomerProvider provider) {
    return ElevatedButton(
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          _formKey.currentState!.save();

          final newCustomer = Customer(
            id: widget.customer?.id ?? DateTime.now().millisecondsSinceEpoch,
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
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: Text(
        isEdit ? 'CẬP NHẬT' : 'THÊM MỚI',
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
