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

  void _saveCustomer(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final provider = Provider.of<CustomerProvider>(context, listen: false);
      final isEdit = widget.customer != null;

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
        _showSuccessSnackbar(context, 'Cập nhật khách hàng thành công!');
      } else {
        provider.addCustomer(newCustomer);
        _showSuccessSnackbar(context, 'Thêm khách hàng thành công!');
      }

      Navigator.pop(context);
    }
  }

  void _showSuccessSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: 2),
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
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          if (isEdit)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.white70),
              onPressed: () => _showDeleteDialog(context),
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            shadowColor: Colors.deepPurple.withOpacity(0.2),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Header Icon
                    _buildHeaderIcon(isEdit),
                    const SizedBox(height: 24),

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
                      icon: Icons.phone_iphone_outlined,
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
                      onSaved: (v) => _address = v ?? '',
                    ),
                    const SizedBox(height: 20),

                    _buildMultilineFormField(),
                    const SizedBox(height: 24),

                    _buildDateDisplay(),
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

  Widget _buildHeaderIcon(bool isEdit) {
    return Container(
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
        labelStyle:
            TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w500),
        prefixIcon: Container(
          width: 50,
          padding: EdgeInsets.only(left: 16),
          child: Icon(icon, color: Colors.deepPurple),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      style: TextStyle(fontSize: 16),
      validator: validator,
      onSaved: onSaved,
    );
  }

  Widget _buildMultilineFormField() {
    return TextFormField(
      initialValue: _healthNotes,
      decoration: InputDecoration(
        labelText: 'Ghi chú sức khoẻ',
        labelStyle:
            TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w500),
        prefixIcon: Container(
          width: 50,
          padding: EdgeInsets.only(left: 16),
          child: Icon(Icons.notes_outlined, color: Colors.deepPurple),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      maxLines: 3,
      style: TextStyle(fontSize: 16),
      onSaved: (v) => _healthNotes = v ?? '',
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: _sources.contains(_source) ? _source : _sources.first,
      decoration: InputDecoration(
        labelText: 'Nguồn khách hàng',
        labelStyle:
            TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w500),
        prefixIcon: Container(
          width: 50,
          padding: EdgeInsets.only(left: 16),
          child: Icon(Icons.source_outlined, color: Colors.deepPurple),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      ),
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down, color: Colors.deepPurple),
      style: TextStyle(fontSize: 16, color: Colors.black87),
      items: _sources
          .map((src) => DropdownMenuItem(
                value: src,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    src,
                    style: TextStyle(fontSize: 16),
                  ),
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined,
              color: Colors.deepPurple, size: 24),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ngày tạo',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '${_date.day}/${_date.month}/${_date.year}',
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isEdit) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () => _saveCustomer(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(vertical: 18),
            minimumSize: Size(double.infinity, 50),
          ),
          child: Text(
            isEdit ? 'CẬP NHẬT THÔNG TIN' : 'THÊM KHÁCH HÀNG MỚI',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey,
            padding: EdgeInsets.symmetric(vertical: 16),
            minimumSize: Size(double.infinity, 50),
          ),
          child: Text(
            'HỦY BỎ',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 60,
                  color: Colors.orange,
                ),
                SizedBox(height: 16),
                Text(
                  'Xóa khách hàng?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Bạn có chắc chắn muốn xóa khách hàng này? Hành động này không thể hoàn tác.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('HỦY'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final provider = Provider.of<CustomerProvider>(
                              context,
                              listen: false);
                          provider.deleteCustomer(widget.customer!.id!);
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                          _showSuccessSnackbar(
                              context, 'Đã xóa khách hàng thành công');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('XÓA'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
