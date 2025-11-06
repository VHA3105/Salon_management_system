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
  late String _email;
  late String _source;

  final List<String> _sources = [
    'Facebook',
    'Zalo',
    'Website',
    'TikTok',
    'Tự đến',
    'Khác',
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _name = c?.name ?? '';
    _phone = c?.phone ?? '';
    _email = c?.email ?? '';
    _source = c?.source ?? _sources.first;
  }

  Future<void> _saveCustomer(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final provider = Provider.of<CustomerProvider>(context, listen: false);
      final isEdit = widget.customer != null;

      final newCustomer = Customer(
        id: widget.customer?.id,
        name: _name.trim(),
        phone: _phone.trim(),
        email: _email.trim(),
        source: _source,
      );

      try {
        if (isEdit) {
          await provider.updateCustomer(newCustomer);
          _showSnackbar(context, 'Cập nhật khách hàng thành công!');
        } else {
          await provider.addCustomer(newCustomer);
          _showSnackbar(context, 'Thêm khách hàng thành công!');
        }
        Navigator.pop(context);
      } catch (e) {
        _showSnackbar(context, 'Lỗi: ${e.toString()}', isError: true);
      }
    }
  }

  void _showSnackbar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle,
                color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Chỉnh sửa khách hàng' : 'Thêm khách hàng',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: () => _showDeleteDialog(context),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.shade50,
              Colors.blue.shade50,
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 12,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            shadowColor: Colors.deepPurple.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildHeaderIcon(isEdit),
                    const SizedBox(height: 24),
                    _buildFormField(
                      initialValue: _name,
                      label: 'Họ và tên',
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v!.isEmpty ? 'Vui lòng nhập họ tên' : null,
                      onSaved: (v) => _name = v!,
                    ),
                    const SizedBox(height: 20),
                    _buildFormField(
                      initialValue: _phone,
                      label: 'Số điện thoại',
                      icon: Icons.phone_iphone_outlined,
                      validator: (v) =>
                          v!.isEmpty ? 'Vui lòng nhập số điện thoại' : null,
                      onSaved: (v) => _phone = v!,
                    ),
                    const SizedBox(height: 20),
                    _buildFormField(
                      initialValue: _email,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      validator: (v) =>
                          v!.isEmpty ? 'Vui lòng nhập email' : null,
                      onSaved: (v) => _email = v!,
                    ),
                    const SizedBox(height: 20),
                    _buildDropdownField(),
                    const SizedBox(height: 32),
                    _buildActionButtons(context, isEdit),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(bool isEdit) => Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isEdit ? Icons.edit_outlined : Icons.person_add_alt_1,
          size: 40,
          color: Colors.deepPurple,
        ),
      );

  Widget _buildFormField({
    required String initialValue,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    required void Function(String?) onSaved,
  }) =>
      TextFormField(
        initialValue: initialValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            color: Colors.deepPurple,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            child: Icon(icon, color: Colors.deepPurple),
          ),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.deepPurple, width: 2)),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        style: const TextStyle(fontSize: 16),
        validator: validator,
        onSaved: onSaved,
      );

  Widget _buildDropdownField() => DropdownButtonFormField<String>(
        value: _sources.contains(_source) ? _source : _sources.first,
        decoration: InputDecoration(
          labelText: 'Nguồn khách hàng',
          labelStyle: const TextStyle(
              color: Colors.deepPurple, fontWeight: FontWeight.w500),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            child: Icon(Icons.source_outlined, color: Colors.deepPurple),
          ),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.deepPurple, width: 2)),
          filled: true,
          fillColor: Colors.white,
        ),
        dropdownColor: Colors.white,
        icon: const Icon(Icons.arrow_drop_down, color: Colors.deepPurple),
        style: const TextStyle(fontSize: 16, color: Colors.black87),
        items: _sources
            .map((src) => DropdownMenuItem(
                  value: src,
                  child: Text(src, style: const TextStyle(fontSize: 16)),
                ))
            .toList(),
        onChanged: (v) => setState(() => _source = v ?? _sources.first),
        onSaved: (v) => _source = v ?? _sources.first,
      );

  Widget _buildActionButtons(BuildContext context, bool isEdit) => Column(
        children: [
          ElevatedButton(
            onPressed: () => _saveCustomer(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 18),
            ),
            child: Text(
              isEdit ? 'CẬP NHẬT THÔNG TIN' : 'THÊM KHÁCH HÀNG MỚI',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
                foregroundColor: Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('HỦY BỎ',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ],
      );

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa khách hàng?'),
        content: const Text(
            'Bạn có chắc chắn muốn xóa khách hàng này? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('HỦY')),
          ElevatedButton(
            onPressed: () async {
              final provider =
                  Provider.of<CustomerProvider>(context, listen: false);
              await provider.deleteCustomer(widget.customer!.id!.toString());
              Navigator.pop(context);
              Navigator.pop(context);
              _showSnackbar(context, 'Đã xóa khách hàng thành công!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('XÓA'),
          ),
        ],
      ),
    );
  }
}
