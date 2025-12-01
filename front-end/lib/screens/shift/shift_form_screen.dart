import 'package:flutter/material.dart';
import './models/shift_model.dart';
import './services/shift_service.dart';

class ShiftFormScreen extends StatefulWidget {
  final Shift? shift;
  const ShiftFormScreen({Key? key, this.shift}) : super(key: key);

  @override
  _ShiftFormScreenState createState() => _ShiftFormScreenState();
}

class _ShiftFormScreenState extends State<ShiftFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ShiftService();

  late TextEditingController _nameController;
  late TextEditingController _breakController;

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isOvertime = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.shift?.name ?? '');
    _breakController = TextEditingController(
        text: widget.shift?.breakMinutes.toString() ?? '0');
    _isOvertime = widget.shift?.isOvertime ?? false;

    // Parse thời gian từ ISO string nếu đang ở chế độ Edit
    if (widget.shift != null) {
      _startTime = _parseTime(widget.shift!.startTime);
      _endTime = _parseTime(widget.shift!.endTime);
    }
  }

  // Hàm helper: Chuyển ISO String (server) -> TimeOfDay (Flutter)
  TimeOfDay _parseTime(String isoString) {
    DateTime dt = DateTime.parse(isoString)
        .toLocal(); // Chuyển về giờ địa phương hiển thị
    return TimeOfDay(hour: dt.hour, minute: dt.minute);
  }

  // Hàm helper: Chuyển TimeOfDay (Flutter) -> ISO String (server)
  // Gắn vào ngày 1970-01-01 để chuẩn format Time trong DB
  String _formatToIso(TimeOfDay time) {
    final now = DateTime.now();
    // Tạo datetime với ngày cố định (hoặc ngày hiện tại), chỉ quan trọng giờ phút
    final dtLocal =
        DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return dtLocal.toUtc().toIso8601String();
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (_startTime ?? const TimeOfDay(hour: 8, minute: 0))
          : (_endTime ?? const TimeOfDay(hour: 17, minute: 0)),
    );
    if (picked != null) {
      setState(() {
        if (isStart)
          _startTime = picked;
        else
          _endTime = picked;
      });
    }
  }

  Future<void> _saveShift() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Vui lòng chọn Giờ bắt đầu và Giờ kết thúc')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final shift = Shift(
      name: _nameController.text,
      startTime: _formatToIso(_startTime!),
      endTime: _formatToIso(_endTime!),
      breakMinutes: int.tryParse(_breakController.text) ?? 0,
      isOvertime: _isOvertime,
    );

    try {
      if (widget.shift == null) {
        await _service.createShift(shift);
      } else {
        await _service.updateShift(widget.shift!.id!, shift);
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.shift == null ? 'Tạo Ca Làm' : 'Sửa Ca Làm')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration:
                    const InputDecoration(labelText: 'Tên Ca (VD: Ca Sáng)'),
                validator: (v) => v!.isEmpty ? 'Nhập tên ca' : null,
              ),
              const SizedBox(height: 16),

              // Chọn giờ
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Bắt đầu'),
                      subtitle: Text(_startTime?.format(context) ?? 'Chọn giờ'),
                      onTap: () => _selectTime(context, true),
                      tileColor: Colors.grey[200],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ListTile(
                      title: const Text('Kết thúc'),
                      subtitle: Text(_endTime?.format(context) ?? 'Chọn giờ'),
                      onTap: () => _selectTime(context, false),
                      tileColor: Colors.grey[200],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _breakController,
                decoration:
                    const InputDecoration(labelText: 'Thời gian nghỉ (phút)'),
                keyboardType: TextInputType.number,
              ),

              SwitchListTile(
                title: const Text('Là ca tăng ca (Overtime)?'),
                value: _isOvertime,
                onChanged: (val) => setState(() => _isOvertime = val),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveShift,
                child: const Text('Lưu Ca Làm Việc'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
