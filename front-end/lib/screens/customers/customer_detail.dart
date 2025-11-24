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

  bool _isLoading = false;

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
    _source = c?.sourceCustomer ?? _sources.first; // ✔ sửa chuẩn
    _address = c?.address ?? '';
    _healthNotes = c?.healthNotes ?? '';
    _date = c?.date ?? DateTime.now();
  }

  // =============================
  // 🔵 SAVE CUSTOMER
  // =============================
  Future<void> _saveCustomer(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    final provider = Provider.of<CustomerProvider>(context, listen: false);
    final isEdit = widget.customer != null;

    setState(() => _isLoading = true);

    final newCustomer = Customer(
      id: widget.customer?.id ?? 0,
      name: _name,
      phone: _phone,
      date: _date,
      sourceCustomer: _source, // ✔ sửa chuẩn
      address: _address,
      healthNotes: _healthNotes,
    );

    bool success = false;

    if (isEdit) {
      success = await provider.updateCustomer(newCustomer);
    } else {
      success = await provider.addCustomer(newCustomer);
    }

    setState(() => _isLoading = false);

    if (success) {
      _showSuccessSnackbar(context,
          isEdit ? "Cập nhật thành công!" : "Thêm khách hàng thành công!");
      Navigator.pop(context);
    } else {
      _showErrorSnackbar(context, "Lỗi: Số điện thoại có thể đã tồn tại!");
    }
  }

  // =============================
  // 🔴 DELETE CUSTOMER
  // =============================
  Future<void> _deleteCustomer(BuildContext ctx) async {
    final provider = Provider.of<CustomerProvider>(ctx, listen: false);

    setState(() => _isLoading = true);

    final success = await provider.deleteCustomer(widget.customer!.id!);

    setState(() => _isLoading = false);

    if (success) {
      _showSuccessSnackbar(context, "Xóa khách hàng thành công!");
      Navigator.pop(ctx);
      Navigator.pop(ctx);
    } else {
      _showErrorSnackbar(context, "Không thể xóa khách hàng!");
    }
  }

  void _showSuccessSnackbar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  void _showErrorSnackbar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Chỉnh sửa khách hàng" : "Thêm khách hàng"),
        backgroundColor: Colors.deepPurple,
        actions: [
          if (isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () => _showDeleteDialog(context),
            ),
        ],
      ),
      body: Stack(
        children: [
          _buildForm(context, isEdit),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            )
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool isEdit) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Card(
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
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
                const SizedBox(height: 20),
                _buildFormField(
                  initialValue: _phone,
                  label: 'Số điện thoại',
                  icon: Icons.phone_android,
                  validator: (v) =>
                      v!.isEmpty ? 'Vui lòng nhập số điện thoại' : null,
                  onSaved: (v) => _phone = v!,
                ),
                const SizedBox(height: 20),
                _buildDropdownField(),
                const SizedBox(height: 20),
                _buildFormField(
                  initialValue: _address,
                  label: 'Địa chỉ',
                  icon: Icons.location_on_outlined,
                  onSaved: (v) => _address = v ?? "",
                ),
                const SizedBox(height: 20),
                _buildMultilineFormField(),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => _saveCustomer(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    isEdit ? "CẬP NHẬT" : "THÊM KHÁCH HÀNG",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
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
    String? Function(String?)? validator,
    required void Function(String?) onSaved,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
      maxLines: 3,
      decoration: InputDecoration(
        labelText: 'Ghi chú sức khỏe',
        prefixIcon: const Icon(Icons.notes_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onSaved: (v) => _healthNotes = v ?? "",
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: _source,
      decoration: InputDecoration(
        labelText: "Nguồn khách hàng",
        prefixIcon: const Icon(Icons.source_outlined),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: _sources
          .map((src) => DropdownMenuItem(
                value: src,
                child: Text(src),
              ))
          .toList(),
      onChanged: (v) => setState(() => _source = v ?? _sources.first),
      onSaved: (v) => _source = v ?? _sources.first,
    );
  }

  // =============================
  // 🗑 SHOW DELETE CONFIRMATION
  // =============================
  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Xóa khách hàng"),
          content: const Text("Bạn có chắc muốn xóa khách hàng này?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              onPressed: () => _deleteCustomer(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("XÓA"),
            ),
          ],
        );
      },
    );
  }
}
