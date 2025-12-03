import 'package:flutter/material.dart';
import './models/shift_model.dart';
import '../shift/provider/shift_provider.dart';

import 'package:provider/provider.dart';

class ShiftFormScreen extends StatefulWidget {
  final Shift? shift;

  const ShiftFormScreen({Key? key, this.shift}) : super(key: key);

  @override
  State<ShiftFormScreen> createState() => _ShiftFormScreenState();
}

class _ShiftFormScreenState extends State<ShiftFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  int _breakMinutes = 0;
  bool _isOvertime = false;
  Color _selectedColor = Colors.blue;

  final List<Color> _colorOptions = [
    Colors.blue,
    Colors.green,
    Colors.purple,
    Colors.orange,
    Colors.red,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.shift != null) {
      _nameController.text = widget.shift!.name;
      _startTime = widget.shift!.startTime;
      _endTime = widget.shift!.endTime;
      _breakMinutes = widget.shift!.breakMinutes;
      _isOvertime = widget.shift!.isOvertime;
      _selectedColor = widget.shift!.color ?? Colors.blue;
    } else {
      // Default values for new shift
      _startTime = const TimeOfDay(hour: 8, minute: 0);
      _endTime = const TimeOfDay(hour: 17, minute: 0);
      _selectedColor = _colorOptions.first;
    }
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime! : _endTime!,
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _saveShift() {
    if (!_formKey.currentState!.validate()) return;

    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn giờ bắt đầu và kết thúc'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final shift = Shift(
      id: widget.shift?.id,
      name: _nameController.text.trim(),
      startTime: _startTime!,
      endTime: _endTime!,
      breakMinutes: _breakMinutes,
      isOvertime: _isOvertime,
      color: _selectedColor,
    );

    final provider = Provider.of<ShiftProvider>(context, listen: false);

    if (widget.shift == null) {
      provider.addShift(shift);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã thêm ca "${shift.name}"'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      provider.updateShift(shift);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã cập nhật ca "${shift.name}"'),
          backgroundColor: Colors.green,
        ),
      );
    }

    Navigator.pop(context);
  }

  double? _calculateTotalHours() {
    if (_startTime == null || _endTime == null) return null;

    final startHour = _startTime!.hour + _startTime!.minute / 60;
    final endHour = _endTime!.hour + _endTime!.minute / 60;
    final workHours = endHour - startHour - (_breakMinutes / 60);
    return workHours > 0 ? workHours : 0;
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = _calculateTotalHours();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.shift == null ? 'Thêm Ca Mới' : 'Sửa Ca Làm Việc',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveShift,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tên ca
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Tên ca làm việc',
                  hintText: 'VD: Ca Sáng, Ca Chiều, Ca Tăng Ca...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.schedule),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập tên ca';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Chọn màu
              const Text(
                'Màu sắc (để dễ phân biệt):',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colorOptions.length,
                  itemBuilder: (context, index) {
                    final color = _colorOptions[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: _selectedColor == color
                                ? Border.all(color: Colors.black, width: 3)
                                : null,
                          ),
                          child: _selectedColor == color
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // Giờ bắt đầu và kết thúc
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Giờ bắt đầu',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectTime(context, true),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time,
                                    color: Colors.blue),
                                const SizedBox(width: 12),
                                Text(
                                  _startTime?.to24Hour() ?? 'Chọn giờ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _startTime == null
                                        ? Colors.grey
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Giờ kết thúc',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectTime(context, false),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time,
                                    color: Colors.red),
                                const SizedBox(width: 12),
                                Text(
                                  _endTime?.to24Hour() ?? 'Chọn giờ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _endTime == null
                                        ? Colors.grey
                                        : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Thời gian nghỉ
              const Text(
                'Thời gian nghỉ (phút)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Slider(
                value: _breakMinutes.toDouble(),
                min: 0,
                max: 120,
                divisions: 24,
                label: '$_breakMinutes phút',
                onChanged: (value) {
                  setState(() {
                    _breakMinutes = value.toInt();
                  });
                },
              ),
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Nghỉ: $_breakMinutes phút',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tăng ca
              SwitchListTile(
                title: const Text(
                  'Ca tăng ca (Overtime)',
                  style: TextStyle(fontSize: 16),
                ),
                subtitle: const Text('Ca làm ngoài giờ hành chính'),
                value: _isOvertime,
                onChanged: (value) {
                  setState(() {
                    _isOvertime = value;
                  });
                },
                secondary: Icon(
                  _isOvertime ? Icons.warning : Icons.check_circle,
                  color: _isOvertime ? Colors.orange : Colors.grey,
                ),
              ),

              const SizedBox(height: 20),

              // Hiển thị tổng thời gian
              if (totalHours != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer, color: Colors.green),
                      const SizedBox(width: 12),
                      Text(
                        'Tổng thời gian làm việc: ${totalHours.toStringAsFixed(1)} giờ',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),

              // Nút lưu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveShift,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.shift == null ? 'THÊM CA MỚI' : 'CẬP NHẬT CA',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
