import 'package:flutter/material.dart';
import 'data/customers_model.dart';

class CustomerFormDialog extends StatefulWidget {
  final CustomerModel? initial;
  final Future<void> Function(CreateCustomerDto dto)? onCreate;
  final Future<void> Function(UpdateCustomerDto dto)? onUpdate;
  const CustomerFormDialog(
      {Key? key, this.initial, this.onCreate, this.onUpdate})
      : super(key: key);

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _sourceCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _date;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    if (c != null) {
      _nameCtrl.text = c.name;
      _phoneCtrl.text = c.phone ?? '';
      _date = c.date;
      if (_date != null) {
        _dateCtrl.text = _toYMD(_date!);
      }
      _sourceCtrl.text = c.sourceCustomer ?? '';
      _addressCtrl.text = c.address ?? '';
      _notesCtrl.text = c.healthNotes ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _sourceCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _toYMD(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = _toYMD(picked); // Hiển thị YYYY-MM-DD
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    // ISO string để BE IsDate parse được
    String? isoDate;
    if (_date != null) {
      isoDate = '${_toYMD(_date!)}T00:00:00.000Z';
    }

    try {
      if (widget.initial == null) {
        // 👇 SỬA 2: Thêm await để đợi API chạy xong
        await widget.onCreate?.call(
          CreateCustomerDto(
            name: _nameCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            date: isoDate,
            sourceCustomer: _sourceCtrl.text.trim().isEmpty
                ? null
                : _sourceCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            healthNotes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          ),
        );
      } else {
        // 👇 SỬA 3: Thêm await ở đây nữa
        await widget.onUpdate?.call(
          UpdateCustomerDto(
            name: _nameCtrl.text.trim(),
            phone:
                _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
            date: isoDate,
            sourceCustomer: _sourceCtrl.text.trim().isEmpty
                ? null
                : _sourceCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            healthNotes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          ),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.initial != null;
    return AlertDialog(
      title: Text(edit ? 'Cập nhật khách hàng' : 'Tạo khách hàng'),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 430,
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                TextFormField(
                  controller: _nameCtrl,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Tên *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                ),
                TextFormField(
                  controller: _phoneCtrl,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Điện thoại *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null,
                ),
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Ngày',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: _saving ? null : _pickDate,
                ),
                TextFormField(
                  controller: _sourceCtrl,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Nguồn khách'),
                ),
                TextFormField(
                  controller: _addressCtrl,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Địa chỉ'),
                ),
                TextFormField(
                  controller: _notesCtrl,
                  enabled: !_saving,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Ghi chú sức khỏe'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text('Hủy')),
        ElevatedButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Text(edit ? 'Lưu' : 'Tạo'),
        ),
      ],
    );
  }
}
