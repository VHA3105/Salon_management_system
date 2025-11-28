import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedService;
  String? _selectedSpecialist;
  String? _selectedRoom;

  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _startTimeController = TextEditingController();
  final TextEditingController _endTimeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Mock data
  final List<Map<String, dynamic>> _services = [
    {'id': '1', 'name': 'Chăm sóc da mặt cơ bản', 'duration': '60 phút'},
    {'id': '2', 'name': 'Triệt lông Laser', 'duration': '45 phút'},
    {'id': '3', 'name': 'Massage body', 'duration': '90 phút'},
    {'id': '4', 'name': 'Điều trị mụn', 'duration': '30 phút'},
  ];

  final List<Map<String, dynamic>> _specialists = [
    {'id': '1', 'name': 'Nguyễn Thị A', 'role': 'Chuyên viên chính'},
    {'id': '2', 'name': 'Trần Văn B', 'role': 'Kỹ thuật viên'},
    {'id': '3', 'name': 'Lê Thị C', 'role': 'Chuyên gia da liễu'},
  ];

  final List<String> _rooms = ['Phòng 1', 'Phòng 2', 'Phòng 3', 'Phòng VIP'];

  Future<void> _selectTime(
      BuildContext context, TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        controller.text = picked.format(context);
      });
    }
  }

  @override
  void dispose() {
    _customerController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Tạo lịch hẹn'),
        centerTitle: true,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Search
              Text(
                'Khách hàng',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _customerController,
                hintText: 'Tìm kiếm khách hàng...',
                prefixIcon: Icons.search,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng chọn khách hàng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Service Dropdown
              Text(
                'Dịch vụ',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CustomDropdown<String>(
                value: _selectedService,
                hintText: 'Chọn dịch vụ',
                items: _services.map((s) => s['id'] as String).toList(),
                itemLabel: (id) {
                  final service = _services.firstWhere((s) => s['id'] == id);
                  return '${service['name']} (${service['duration']})';
                },
                onChanged: (String? value) {
                  setState(() {
                    _selectedService = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Vui lòng chọn dịch vụ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Specialist Dropdown
              Text(
                'Kỹ thuật viên',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CustomDropdown<String>(
                value: _selectedSpecialist,
                hintText: 'Chọn kỹ thuật viên',
                items: _specialists.map((s) => s['id'] as String).toList(),
                itemLabel: (id) {
                  final specialist =
                      _specialists.firstWhere((s) => s['id'] == id);
                  return '${specialist['name']} - ${specialist['role']}';
                },
                onChanged: (String? value) {
                  setState(() {
                    _selectedSpecialist = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Vui lòng chọn kỹ thuật viên';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Room Dropdown
              Text(
                'Phòng',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CustomDropdown<String>(
                value: _selectedRoom,
                hintText: 'Chọn phòng',
                items: _rooms,
                itemLabel: (room) => room,
                onChanged: (String? value) {
                  setState(() {
                    _selectedRoom = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Vui lòng chọn phòng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Time Range
              Text(
                'Thời gian',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _startTimeController,
                      hintText: 'Giờ bắt đầu',
                      prefixIcon: Icons.access_time,
                      readOnly: true,
                      onTap: () => _selectTime(context, _startTimeController),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Chọn giờ';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _endTimeController,
                      hintText: 'Giờ kết thúc',
                      prefixIcon: Icons.access_time,
                      readOnly: true,
                      onTap: () => _selectTime(context, _endTimeController),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Chọn giờ';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Notes
              Text(
                'Ghi chú',
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _notesController,
                hintText: 'Nhập ghi chú (nếu có)',
                prefixIcon: Icons.note_alt,
                maxLines: 3,
              ),
              const SizedBox(height: 40),

              // Create Appointment Button
              CustomButton(
                text: 'Tạo lịch hẹn',
                icon: Icons.check,
                onPressed: _handleCreateAppointment,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleCreateAppointment() {
    if (_formKey.currentState!.validate()) {
      // Get selected service and specialist names
      final selectedService = _services.firstWhere(
        (s) => s['id'] == _selectedService,
        orElse: () => {'name': ''},
      );
      final selectedSpecialist = _specialists.firstWhere(
        (s) => s['id'] == _selectedSpecialist,
        orElse: () => {'name': ''},
      );

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Xác nhận tạo lịch hẹn'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                icon: Icons.person,
                label: 'Khách hàng',
                value: _customerController.text,
              ),
              const SizedBox(height: 8),
              InfoRow(
                icon: Icons.spa,
                label: 'Dịch vụ',
                value: selectedService['name'],
              ),
              const SizedBox(height: 8),
              InfoRow(
                icon: Icons.person_outline,
                label: 'Kỹ thuật viên',
                value: selectedSpecialist['name'],
              ),
              const SizedBox(height: 8),
              InfoRow(
                icon: Icons.meeting_room,
                label: 'Phòng',
                value: _selectedRoom ?? '',
              ),
              const SizedBox(height: 8),
              InfoRow(
                icon: Icons.schedule,
                label: 'Thời gian',
                value:
                    '${_startTimeController.text} - ${_endTimeController.text}',
              ),
              if (_notesController.text.isNotEmpty) ...[
                const SizedBox(height: 8),
                InfoRow(
                  icon: Icons.note,
                  label: 'Ghi chú',
                  value: _notesController.text,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            CustomButton(
              text: 'Xác nhận',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tạo lịch hẹn thành công!'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
                Navigator.pop(context); // Go back to previous screen
              },
            ),
          ],
        ),
      );
    }
  }
}
