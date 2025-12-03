import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../utils/app_theme.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_button.dart';
import './appointment_provider.dart';
import 'models/appointment_model.dart';

// Class để quản lý status options
class StatusOption {
  final String value;
  final String label;
  final Color color;

  const StatusOption({
    required this.value,
    required this.label,
    required this.color,
  });
}

class EditAppointmentScreen extends StatefulWidget {
  final int appointmentId;

  const EditAppointmentScreen({super.key, required this.appointmentId});

  @override
  State<EditAppointmentScreen> createState() => _EditAppointmentScreenState();
}

class _EditAppointmentScreenState extends State<EditAppointmentScreen> {
  late Appointment _appointment;
  bool _isLoading = true;
  bool _isSaving = false;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _serviceNameController = TextEditingController();
  final _technicianNameController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedStartTime = TimeOfDay.now();
  TimeOfDay _selectedEndTime = TimeOfDay.now();
  double _servicePrice = 0.0;
  int _selectedRoom = 1;
  String _selectedStatus = 'confirmed';

  // Danh sách dữ liệu mẫu - cập nhật theo provider của bạn
  final List<String> _services = [
    'Massage Thư Giãn',
    'Massage Trị Liệu',
    'Massage Chân',
    'Massage Body',
    'Massage Đầu',
    'Massage Toàn Thân',
    'Massage Thái',
    'Massage Shiatsu'
  ];

  final List<String> _technicians = [
    'Trần Thị B',
    'Phạm Thị D',
    'Nguyễn Văn G',
    'Lê Văn H',
    'Võ Thị I'
  ];

  final List<int> _rooms = [1, 2, 3, 4, 5, 6];

  // Status options - hỗ trợ cả tiếng Anh và tiếng Việt
  final List<StatusOption> _statusOptions = const [
    StatusOption(value: 'pending', label: 'Chờ xác nhận', color: Colors.amber),
    StatusOption(value: 'confirmed', label: 'Đã xác nhận', color: Colors.blue),
    StatusOption(
        value: 'in_progress', label: 'Đang thực hiện', color: Colors.purple),
    StatusOption(
        value: 'dang_thực_hiện', label: 'Đang thực hiện', color: Colors.purple),
    StatusOption(
        value: 'completed', label: 'Đã hoàn thành', color: Colors.green),
    StatusOption(value: 'cancelled', label: 'Đã hủy', color: Colors.red),
  ];

  @override
  void initState() {
    super.initState();
    _loadAppointmentData();
  }

  void _loadAppointmentData() {
    final provider = Provider.of<AppointmentProvider>(context, listen: false);
    final appointment = provider.getAppointmentById(widget.appointmentId);

    if (appointment != null) {
      _appointment = appointment;
      _initializeControllers();
    }
    setState(() => _isLoading = false);
  }

  // Hàm chuẩn hóa status
  String _normalizeStatus(String status) {
    final statusMap = {
      'dang_thực_hiện': 'in_progress',
      'đang_thực_hiện': 'in_progress',
      'dang_thuc_hien': 'in_progress',
      'in-progress': 'in_progress',
      'in progress': 'in_progress',
      'cho_xac_nhan': 'pending',
      'chờ_xác_nhận': 'pending',
      'da_xac_nhan': 'confirmed',
      'đã_xác_nhận': 'confirmed',
      'da_hoan_thanh': 'completed',
      'đã_hoàn_thành': 'completed',
      'da_huy': 'cancelled',
      'đã_hủy': 'cancelled',
    };

    // Nếu status đã có trong options, giữ nguyên
    if (_statusOptions.any((option) => option.value == status)) {
      return status;
    }

    // Map về giá trị chuẩn
    return statusMap[status.toLowerCase()] ?? 'pending';
  }

  void _initializeControllers() {
    _customerNameController.text = _appointment.customerName ?? '';
    _customerPhoneController.text = '0398765432'; // Mock data phù hợp hơn
    _customerEmailController.text =
        '${_appointment.customerName?.toLowerCase().replaceAll(' ', '_')}@email.com' ??
            'customer${_appointment.customerId}@email.com';
    _serviceNameController.text = _appointment.serviceName ?? '';
    _technicianNameController.text = _appointment.ktvName ?? '';
    _notesController.text = _appointment.notes ?? '';
    _servicePrice = _appointment.servicePrice ?? 0.0;
    _selectedRoom = _appointment.resourceId;

    // Chuẩn hóa status trước khi gán
    _selectedStatus = _normalizeStatus(_appointment.status);

    // Parse date and time
    try {
      final startDate = DateTime.parse(_appointment.startTime);
      _selectedDate = startDate;
      _selectedStartTime =
          TimeOfDay(hour: startDate.hour, minute: startDate.minute);

      if (_appointment.endTime.isNotEmpty) {
        final endDate = DateTime.parse(_appointment.endTime);
        _selectedEndTime =
            TimeOfDay(hour: endDate.hour, minute: endDate.minute);
      } else {
        // Nếu không có endTime, tính dựa trên thời lượng mặc định 1 giờ
        _selectedEndTime =
            TimeOfDay(hour: startDate.hour + 1, minute: startDate.minute);
      }
    } catch (e) {
      print('Error parsing date: $e');
    }

    _calculatePrice();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _calculatePrice();
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime,
    );
    if (picked != null && picked != _selectedStartTime) {
      setState(() => _selectedStartTime = picked);
      _adjustEndTime();
      _calculatePrice();
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime,
    );
    if (picked != null && picked != _selectedEndTime) {
      // Kiểm tra thời gian kết thúc phải sau thời gian bắt đầu
      final startMinutes =
          _selectedStartTime.hour * 60 + _selectedStartTime.minute;
      final endMinutes = picked.hour * 60 + picked.minute;

      if (endMinutes <= startMinutes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thời gian kết thúc phải sau thời gian bắt đầu'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _selectedEndTime = picked);
      _calculatePrice();
    }
  }

  void _adjustEndTime() {
    // Tự động điều chỉnh thời gian kết thúc nếu cần
    final startMinutes =
        _selectedStartTime.hour * 60 + _selectedStartTime.minute;
    final endMinutes = _selectedEndTime.hour * 60 + _selectedEndTime.minute;

    if (endMinutes <= startMinutes) {
      setState(() {
        _selectedEndTime = TimeOfDay(
          hour: _selectedStartTime.hour + 1,
          minute: _selectedStartTime.minute,
        );
      });
    }
  }

  void _calculatePrice() {
    // Tính giá dựa trên dịch vụ và thời lượng
    final duration = _calculateDurationInMinutes();
    double basePrice = 0;

    // Bảng giá dịch vụ theo provider của bạn
    final priceMap = {
      'Massage Thư Giãn': 250000.0,
      'Massage Trị Liệu': 350000.0,
      'Massage Chân': 200000.0,
      'Massage Body': 400000.0,
      'Massage Đầu': 150000.0,
      'Massage Toàn Thân': 450000.0,
      'Massage Thái': 500000.0,
      'Massage Shiatsu': 380000.0,
    };

    basePrice = priceMap[_serviceNameController.text] ?? 300000.0;

    // Tính thêm phí theo thời lượng (mỗi 30 phút thêm 20%)
    final extraSessions = (duration - 60) ~/ 30;
    if (extraSessions > 0) {
      basePrice += basePrice * 0.2 * extraSessions;
    }

    setState(() => _servicePrice = basePrice);
  }

  int _calculateDurationInMinutes() {
    final startMinutes =
        _selectedStartTime.hour * 60 + _selectedStartTime.minute;
    final endMinutes = _selectedEndTime.hour * 60 + _selectedEndTime.minute;
    return endMinutes - startMinutes;
  }

  String _formatDuration() {
    final minutes = _calculateDurationInMinutes();
    if (minutes <= 0) return '0 phút';

    if (minutes < 60) {
      return '$minutes phút';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return remainingMinutes > 0
          ? '$hours giờ $remainingMinutes phút'
          : '$hours giờ';
    }
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}đ';
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      // Tạo thời gian bắt đầu và kết thúc
      final startDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedStartTime.hour,
        _selectedStartTime.minute,
      );

      final endDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedEndTime.hour,
        _selectedEndTime.minute,
      );

      // Kiểm tra tính hợp lệ của thời gian
      if (endDateTime.isBefore(startDateTime)) {
        throw Exception('Thời gian kết thúc phải sau thời gian bắt đầu');
      }

      // Chuẩn hóa status trước khi lưu (luôn dùng in_progress thay vì dang_thực_hiện)
      final normalizedStatus =
          _selectedStatus == 'dang_thực_hiện' ? 'in_progress' : _selectedStatus;

      // Cập nhật thông tin lịch hẹn
      final updatedAppointment = _appointment.copyWith(
        customerName: _customerNameController.text.trim(),
        serviceName: _serviceNameController.text,
        ktvName: _technicianNameController.text,
        servicePrice: _servicePrice,
        resourceId: _selectedRoom,
        notes: _notesController.text.trim(),
        status: normalizedStatus,
        startTime: startDateTime.toIso8601String(),
        endTime: endDateTime.toIso8601String(),
      );

      // Cập nhật trong provider - SỬA: sử dụng hàm updateAppointmentDetails
      final provider = Provider.of<AppointmentProvider>(context, listen: false);
      provider.updateAppointmentDetails(updatedAppointment);

      // Hiển thị thông báo thành công
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cập nhật lịch hẹn thành công!'),
          backgroundColor: AppTheme.successColor,
          duration: Duration(seconds: 2),
        ),
      );

      // Quay lại màn hình trước
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa lịch hẹn'),
        content: const Text(
            'Bạn có chắc chắn muốn xóa lịch hẹn này? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider =
                  Provider.of<AppointmentProvider>(context, listen: false);
              provider.deleteMockAppointment(widget.appointmentId);
              Navigator.pop(context); // Đóng dialog
              Navigator.pop(context); // Quay lại màn hình trước

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa lịch hẹn thành công'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Xác nhận xóa'),
          ),
        ],
      ),
    );
  }

  void _showDiscardDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy thay đổi'),
        content: const Text('Bạn có chắc muốn hủy tất cả thay đổi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tiếp tục chỉnh sửa'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child:
                const Text('Hủy thay đổi', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  bool _hasChanges() {
    return _customerNameController.text != _appointment.customerName ||
        _serviceNameController.text != _appointment.serviceName ||
        _technicianNameController.text != _appointment.ktvName ||
        _notesController.text != _appointment.notes ||
        _servicePrice != _appointment.servicePrice ||
        _selectedRoom != _appointment.resourceId ||
        _selectedStatus != _appointment.status;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.scaffoldBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        // Kiểm tra xem có thay đổi không
        if (_hasChanges()) {
          _showDiscardDialog();
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: AppTheme.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              if (_hasChanges()) {
                _showDiscardDialog();
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: const Text(
            'Chỉnh sửa lịch hẹn',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _showDeleteDialog,
            ),
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: CircularProgressIndicator(
                  color: AppTheme.primaryColor,
                  strokeWidth: 2,
                ),
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header với ID lịch hẹn
                _buildAppointmentHeader(),
                const SizedBox(height: 16),

                // Thông tin khách hàng
                _buildCustomerInfoSection(),
                const SizedBox(height: 16),

                // Thông tin dịch vụ
                _buildServiceInfoSection(),
                const SizedBox(height: 16),

                // Thời gian và phòng
                _buildTimeAndRoomSection(),
                const SizedBox(height: 16),

                // Trạng thái
                _buildStatusSection(),
                const SizedBox(height: 16),

                // Ghi chú
                _buildNotesSection(),
                const SizedBox(height: 16),

                // Thông tin giá
                _buildPriceSection(),
                const SizedBox(height: 24),

                // Nút hành động
                _buildActionButtons(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_note,
            color: AppTheme.primaryColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mã lịch hẹn: APT${_appointment.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ngày tạo: ${_formatDate(_appointment.startTime)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateTime) {
    try {
      final DateTime date = DateTime.parse(dateTime);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateTime;
    }
  }

  Widget _buildCustomerInfoSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin khách hàng',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _customerNameController,
            decoration: const InputDecoration(
              labelText: 'Họ và tên',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập tên khách hàng';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _customerPhoneController,
            decoration: const InputDecoration(
              labelText: 'Số điện thoại',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập số điện thoại';
              }
              if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value)) {
                return 'Số điện thoại không hợp lệ';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _customerEmailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập email';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                return 'Email không hợp lệ';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildServiceInfoSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin dịch vụ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _serviceNameController.text.isEmpty
                ? null
                : _serviceNameController.text,
            decoration: const InputDecoration(
              labelText: 'Dịch vụ',
              prefixIcon: Icon(Icons.medical_services),
              border: OutlineInputBorder(),
            ),
            items: _services.map((service) {
              return DropdownMenuItem(
                value: service,
                child: Text(service),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _serviceNameController.text = value!;
                _calculatePrice();
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng chọn dịch vụ';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _technicianNameController.text.isEmpty
                ? null
                : _technicianNameController.text,
            decoration: const InputDecoration(
              labelText: 'Chuyên viên',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
            items: _technicians.map((technician) {
              return DropdownMenuItem(
                value: technician,
                child: Text(technician),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _technicianNameController.text = value!);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng chọn chuyên viên';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeAndRoomSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thời gian & Phòng',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: _selectedRoom,
                  decoration: const InputDecoration(
                    labelText: 'Phòng',
                    prefixIcon: Icon(Icons.meeting_room),
                    border: OutlineInputBorder(),
                  ),
                  items: _rooms.map((room) {
                    return DropdownMenuItem(
                      value: room,
                      child: Text('Phòng $room'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedRoom = value!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectStartTime(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Thời gian bắt đầu',
                      prefixIcon: Icon(Icons.access_time),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_selectedStartTime.format(context)),
                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _selectEndTime(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Thời gian kết thúc',
                      prefixIcon: Icon(Icons.access_time),
                      border: OutlineInputBorder(),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_selectedEndTime.format(context)),
                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[100]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tổng thời lượng:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  _formatDuration(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection() {
    // Đảm bảo selectedStatus có trong options
    final validStatus =
        _statusOptions.any((option) => option.value == _selectedStatus)
            ? _selectedStatus
            : _statusOptions.first.value;

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trạng thái lịch hẹn',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: validStatus,
            decoration: const InputDecoration(
              labelText: 'Trạng thái',
              prefixIcon: Icon(Icons.info_outline),
              border: OutlineInputBorder(),
            ),
            items: _statusOptions.map((status) {
              return DropdownMenuItem<String>(
                value: status.value,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: status.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(status.label),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedStatus = value);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ghi chú',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Ghi chú thêm',
              hintText: 'Nhập ghi chú về khách hàng, yêu cầu đặc biệt...',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin giá',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[100]!),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Giá dịch vụ:',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      _formatPrice(_servicePrice),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[300]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Giá được tính tự động dựa trên dịch vụ và thời lượng',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Cập nhật',
                icon: Icons.save,
                onPressed: _isSaving ? null : _saveChanges,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                text: 'Đặt lại',
                icon: Icons.refresh,
                isOutlined: true,
                onPressed: _isSaving ? null : _initializeControllers,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'Gửi thông báo',
          icon: Icons.notifications,
          backgroundColor: Colors.orange,
          onPressed: _isSaving
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã gửi thông báo thay đổi cho khách hàng'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                },
        ),
      ],
    );
  }
}
