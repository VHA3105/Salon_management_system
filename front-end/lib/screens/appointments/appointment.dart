import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../appointments/models/appointment_model.dart';
import 'appointment_service.dart';
import 'appointment_provider.dart';
import 'appointment_utils.dart';
import 'package:provider/provider.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class AppointmentListScreen extends StatelessWidget {
  const AppointmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppointmentProvider>(context);
    final list = provider.appointments;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản Lý Lịch Hẹn"),
        backgroundColor: Colors.blue[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              provider.createMockAppointment();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã tạo lịch hẹn mới'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              provider.loadMockAppointments();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã tải dữ liệu mock'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 20),
                      Text(
                        'Chưa có lịch hẹn nào',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: () => provider.loadMockAppointments(),
                        icon: const Icon(Icons.data_usage),
                        label: const Text('Tải Dữ Liệu Mẫu'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final appointment = list[index];
                    return _buildAppointmentCard(
                        appointment, provider, context);
                  },
                ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    // ✅ SỬA: Sử dụng AppointmentUtils để lấy thông tin trạng thái
    final statusText = AppointmentUtils.getStatusText(appointment.status);
    final statusColor = AppointmentUtils.getStatusColor(appointment.status);
    final statusBackgroundColor =
        AppointmentUtils.getStatusBackgroundColor(appointment.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
        title: Text(
          appointment.customerName ?? 'Khách hàng',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${appointment.serviceName}'),
            const SizedBox(height: 4),
            // ✅ HIỂN THỊ BADGE VỚI MÀU SẮC
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusBackgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: statusColor, width: 1),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: _buildActionButton(appointment, provider),
        onTap: () {
          // Navigation code...
        },
      ),
    );
  }

  Widget _buildActionButton(
      Appointment appointment, AppointmentProvider provider) {
    // ✅ SỬA: Xử lý cả trạng thái tiếng Anh và Việt
    final status = appointment.status.toLowerCase();

    if (status == 'pending' || status == 'chờ_xác_nhận') {
      return IconButton(
        icon: const Icon(Icons.check, color: Colors.green),
        onPressed: () {
          provider.updateAppointmentStatus(appointment.id, 'đã_xác_nhận');
        },
      );
    } else if (status == 'confirmed' || status == 'đã_xác_nhận') {
      return IconButton(
        icon: const Icon(Icons.play_arrow, color: Colors.blue),
        onPressed: () {
          provider.updateAppointmentStatus(appointment.id, 'đang_thực_hiện');
        },
      );
    } else if (status == 'in_progress' || status == 'đang_thực_hiện') {
      return IconButton(
        icon: const Icon(Icons.stop, color: Colors.orange),
        onPressed: () {
          provider.updateAppointmentStatus(appointment.id, 'hoàn_thành');
        },
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.replay, color: Colors.blue),
            onPressed: () {
              provider.updateAppointmentStatus(appointment.id, 'chờ_xác_nhận');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              provider.deleteMockAppointment(appointment.id);
            },
          ),
        ],
      );
    }
  }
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

  // ✅ THÊM BIẾN CHO VALIDATION
  DateTime? _selectedStartDateTime;
  DateTime? _selectedEndDateTime;
  String? _timeValidationError;
  final AppointmentService _appointmentService = AppointmentService();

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

  // ✅ VALIDATION: KIỂM TRA RÀNG BUỘC THỜI GIAN
  String? _validateTime(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return 'Vui lòng chọn đầy đủ thời gian bắt đầu và kết thúc';
    }

    if (end.isBefore(start)) {
      return 'Thời gian kết thúc phải sau thời gian bắt đầu';
    }

    final duration = end.difference(start);
    if (duration.inMinutes < 30) {
      return 'Thời gian kết thúc phải sau ít nhất 30 phút';
    }

    if (start.isBefore(DateTime.now())) {
      return 'Thời gian bắt đầu không thể ở quá khứ';
    }

    return null;
  }

  // ✅ CẬP NHẬT HÀM CHỌN THỜI GIAN
  Future<void> _selectTime(BuildContext context,
      TextEditingController controller, bool isStartTime) async {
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
      final now = DateTime.now();
      final selectedDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );

      setState(() {
        controller.text = picked.format(context);

        if (isStartTime) {
          _selectedStartDateTime = selectedDateTime;
          // ✅ TỰ ĐỘNG TÍNH THỜI GIAN KẾT THÚC (60 phút sau)
          if (_selectedEndDateTime == null ||
              _selectedEndDateTime!
                  .isBefore(selectedDateTime.add(const Duration(minutes: 30)))) {
            _selectedEndDateTime = selectedDateTime.add(const Duration(minutes: 60));
            _endTimeController.text =
                TimeOfDay.fromDateTime(_selectedEndDateTime!).format(context);
          }
        } else {
          _selectedEndDateTime = selectedDateTime;
        }

        // ✅ KIỂM TRA VALIDATION SAU KHI CHỌN THỜI GIAN
        _timeValidationError =
            _validateTime(_selectedStartDateTime, _selectedEndDateTime);
      });
    }
  }

  // ✅ HÀM TẠO APPOINTMENT VỚI VALIDATION ĐẦY ĐỦ
  void _handleCreateAppointment() async {
    // ✅ KIỂM TRA VALIDATION THỜI GIAN TRƯỚC
    final timeError =
        _validateTime(_selectedStartDateTime, _selectedEndDateTime);
    if (timeError != null) {
      setState(() {
        _timeValidationError = timeError;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(timeError),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      try {
        // ✅ CHUYỂN ĐỔI DỮ LIỆU TỪ UI SANG DTO
        final selectedService = _services.firstWhere(
          (s) => s['id'] == _selectedService,
        );
        final selectedSpecialist = _specialists.firstWhere(
          (s) => s['id'] == _selectedSpecialist,
        );

        // ✅ TẠO DTO VỚI VALIDATION
        final dto = CreateAppointmentDto(
          startTime: _selectedStartDateTime!.toIso8601String(),
          endTime: _selectedEndDateTime!.toIso8601String(),
          serviceId: int.parse(_selectedService!),
          customerId: 1, // ✅ CẦN LẤY TỪ CUSTOMER SEARCH
          ktvId: int.parse(_selectedSpecialist!),
          resourceId: _rooms.indexOf(_selectedRoom!) + 1,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );

        // ✅ HIỂN THỊ XÁC NHẬN TRƯỚC KHI TẠO
        await _showConfirmationDialog(selectedService, selectedSpecialist, dto);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  // ✅ HIỂN THỊ DIALOG XÁC NHẬN
  Future<void> _showConfirmationDialog(
    Map<String, dynamic> selectedService,
    Map<String, dynamic> selectedSpecialist,
    CreateAppointmentDto dto,
  ) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận tạo lịch hẹn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(Icons.person, 'Khách hàng', _customerController.text),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.spa, 'Dịch vụ', selectedService['name']),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.person_outline, 'Kỹ thuật viên',
                selectedSpecialist['name']),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.meeting_room, 'Phòng', _selectedRoom ?? ''),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.schedule, 'Thời gian',
                '${_startTimeController.text} - ${_endTimeController.text}'),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.timer, 'Thời lượng',
                '${_selectedEndDateTime!.difference(_selectedStartDateTime!).inMinutes} phút'),
            if (_notesController.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildInfoRow(Icons.note, 'Ghi chú', _notesController.text),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog
              await _createAppointment(dto);
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  // ✅ HELPER WIDGET CHO INFO ROW
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              Text(value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  // ✅ TẠO APPOINTMENT THỰC SỰ
  Future<void> _createAppointment(CreateAppointmentDto dto) async {
    try {
      await _appointmentService.createAppointment(dto);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tạo lịch hẹn thành công!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.pop(context); // Quay lại màn hình trước
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi tạo lịch hẹn: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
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
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Search
              const Text(
                'Khách hàng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _customerController,
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm khách hàng...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng chọn khách hàng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Service Dropdown
              const Text(
                'Dịch vụ',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedService,
                hint: const Text('Chọn dịch vụ'),
                items: _services.map((service) {
                  return DropdownMenuItem<String>(
                    value: service['id'],
                    child: Text('${service['name']} (${service['duration']})'),
                  );
                }).toList(),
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
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),

              // Specialist Dropdown
              const Text(
                'Kỹ thuật viên',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedSpecialist,
                hint: const Text('Chọn kỹ thuật viên'),
                items: _specialists.map((specialist) {
                  return DropdownMenuItem<String>(
                    value: specialist['id'],
                    child:
                        Text('${specialist['name']} - ${specialist['role']}'),
                  );
                }).toList(),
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
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),

              // Room Dropdown
              const Text(
                'Phòng',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedRoom,
                hint: const Text('Chọn phòng'),
                items: _rooms.map((room) {
                  return DropdownMenuItem<String>(
                    value: room,
                    child: Text(room),
                  );
                }).toList(),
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
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),

              // Time Range
              const Text(
                'Thời gian',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // ✅ HIỂN THỊ LỖI VALIDATION THỜI GIAN
              if (_timeValidationError != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.errorColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.errorColor, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _timeValidationError!,
                          style: const TextStyle(color: AppTheme.errorColor),
                        ),
                      ),
                    ],
                  ),
                ),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startTimeController,
                      decoration: const InputDecoration(
                        hintText: 'Giờ bắt đầu',
                        prefixIcon: Icon(Icons.access_time),
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                      onTap: () =>
                          _selectTime(context, _startTimeController, true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Chọn giờ bắt đầu';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _endTimeController,
                      decoration: const InputDecoration(
                        hintText: 'Giờ kết thúc',
                        prefixIcon: Icon(Icons.access_time),
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                      onTap: () =>
                          _selectTime(context, _endTimeController, false),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Chọn giờ kết thúc';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              // ✅ HIỂN THỊ THỜI LƯỢNG
              if (_selectedStartDateTime != null &&
                  _selectedEndDateTime != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    color: _selectedEndDateTime!
                                .difference(_selectedStartDateTime!)
                                .inMinutes >=
                            30
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Thời lượng:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '${_selectedEndDateTime!.difference(_selectedStartDateTime!).inMinutes} phút',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _selectedEndDateTime!
                                      .difference(_selectedStartDateTime!)
                                      .inMinutes >=
                                  30
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Notes
              const Text(
                'Ghi chú',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'Nhập ghi chú (nếu có)',
                  prefixIcon: Icon(Icons.note_alt),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 40),

              // Create Appointment Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleCreateAppointment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check),
                      SizedBox(width: 8),
                      Text('Tạo lịch hẹn', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
