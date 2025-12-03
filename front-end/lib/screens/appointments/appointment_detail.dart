import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/constants.dart';
import '../../../widgets/custom_card.dart';
import '../../../widgets/custom_button.dart';
import 'package:provider/provider.dart';
import 'appointment_provider.dart';
import 'models/appointment_model.dart';
import 'appointment_utils.dart';
import 'edit_appointment_screen.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final int appointmentId;

  const AppointmentDetailScreen({super.key, required this.appointmentId});

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  String _currentStatus = AppConstants.statusConfirmed;
  Appointment? _appointment;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppointmentData();
  }

  void _loadAppointmentData() {
    final provider = Provider.of<AppointmentProvider>(context, listen: false);

    // ✅ SỬA: Sử dụng hàm getAppointmentById từ provider
    final Appointment? appointment =
        provider.getAppointmentById(widget.appointmentId);

    if (appointment != null) {
      setState(() {
        _appointment = appointment;
        _currentStatus = _mapStatusToConstant(appointment.status);
        _isLoading = false;
      });
    } else {
      setState(() {
        _appointment = null;
        _isLoading = false;
      });
    }
  }

  String _mapStatusToConstant(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppConstants.statusConfirmed; // Map pending to confirmed
      case 'confirmed':
        return AppConstants.statusConfirmed;
      case 'in_progress':
        return AppConstants.statusInProgress;
      case 'completed':
        return AppConstants.statusCompleted;
      case 'cancelled':
        return AppConstants.statusCancelled;
      default:
        return AppConstants.statusConfirmed;
    }
  }

  String _mapConstantToStatus(String constant) {
    switch (constant) {
      case AppConstants.statusConfirmed:
        return 'confirmed';
      case AppConstants.statusCheckedIn:
        return 'in_progress';
      case AppConstants.statusInProgress:
        return 'in_progress';
      case AppConstants.statusCompleted:
        return 'completed';
      case AppConstants.statusCancelled:
        return 'cancelled';
      default:
        return 'confirmed';
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case AppConstants.statusConfirmed:
        return 'Đã xác nhận';
      case AppConstants.statusCheckedIn:
        return 'Đã check-in';
      case AppConstants.statusInProgress:
        return 'Đang thực hiện';
      case AppConstants.statusCompleted:
        return 'Đã hoàn thành';
      case AppConstants.statusCancelled:
        return 'Đã hủy';
      default:
        return status;
    }
  }

  Map<String, dynamic> _convertToDisplayData(Appointment appointment) {
    return {
      'id': 'APT${appointment.id.toString().padLeft(3, '0')}',
      'customerName':
          appointment.customerName ?? 'Khách hàng ${appointment.customerId}',
      'customerPhone': '(239) 555-0108',
      'customerEmail':
          '${appointment.customerName?.toLowerCase().replaceAll(' ', '')}@email.com' ??
              'customer${appointment.customerId}@email.com',
      'service': appointment.serviceName ?? 'Dịch vụ ${appointment.serviceId}',
      'technician': appointment.ktvName ?? 'KTV ${appointment.ktvId}',
      'room': 'Phòng ${appointment.resourceId}',
      'date': _formatDate(appointment.startTime),
      'time':
          '${_formatTime(appointment.startTime)} - ${appointment.endTime.isEmpty ? 'N/A' : _formatTime(appointment.endTime)}',
      'duration': _calculateDuration(
        appointment.startTime,
        appointment.endTime,
      ),
      'price': _formatPrice(appointment.servicePrice ?? 0),
      'notes': appointment.notes ?? 'Khách hàng đã đặt lịch trước.',
      'status': _currentStatus,
      'createdAt': _formatDate(appointment.startTime),
      'checkInTime': appointment.checkInTime.isEmpty
          ? 'Chưa check-in'
          : _formatDateTime(appointment.checkInTime),
      'checkOutTime': appointment.checkOutTime.isEmpty
          ? 'Chưa check-out'
          : _formatDateTime(appointment.checkOutTime),
    };
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}đ';
  }

  String _formatDate(String dateTime) {
    try {
      final DateTime date = DateTime.parse(dateTime);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateTime;
    }
  }

  String _formatTime(String dateTime) {
    try {
      final DateTime date = DateTime.parse(dateTime);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      final DateTime date = DateTime.parse(dateTime);
      return '${_formatDate(dateTime)} ${_formatTime(dateTime)}';
    } catch (e) {
      return dateTime;
    }
  }

  String _calculateDuration(String startTime, String endTime) {
    if (endTime.isEmpty) return 'N/A';

    try {
      final DateTime start = DateTime.parse(startTime);
      final DateTime end = DateTime.parse(endTime);
      final Duration difference = end.difference(start);
      final int minutes = difference.inMinutes;

      if (minutes < 60) {
        return '$minutes phút';
      } else {
        final int hours = minutes ~/ 60;
        final int remainingMinutes = minutes % 60;
        return remainingMinutes > 0
            ? '$hours giờ $remainingMinutes phút'
            : '$hours giờ';
      }
    } catch (e) {
      return 'N/A';
    }
  }

  // ✅ SỬA: Sử dụng mock functions thay vì API
  void _updateStatus(String newStatus) {
    final provider = Provider.of<AppointmentProvider>(context, listen: false);

    // Cập nhật trạng thái trong provider (mock)
    provider.updateAppointmentStatus(
        widget.appointmentId, _mapConstantToStatus(newStatus));

    setState(() {
      _currentStatus = newStatus;
    });

    String message = '';
    Color? snackBarColor;

    switch (newStatus) {
      case AppConstants.statusCheckedIn:
        message = 'Check-in thành công! Khách hàng đã đến.';
        snackBarColor = AppTheme.primaryColor;
        break;
      case AppConstants.statusInProgress:
        message = 'Đã bắt đầu dịch vụ!';
        snackBarColor = Colors.orange;
        break;
      case AppConstants.statusCompleted:
        message = 'Check-out thành công! Hóa đơn đã được tạo.';
        snackBarColor = AppTheme.successColor;
        break;
      case AppConstants.statusCancelled:
        message = 'Lịch hẹn đã được hủy!';
        snackBarColor = AppTheme.errorColor;
        break;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: snackBarColor,
        duration: const Duration(seconds: 2),
      ),
    );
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

    if (_appointment == null) {
      return Scaffold(
        backgroundColor: AppTheme.scaffoldBackground,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              const Text("Không tìm thấy lịch hẹn", style: AppTheme.headlineSmall),
              const SizedBox(height: 16),
              CustomButton(
                text: 'Quay lại',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    }

    final displayData = _convertToDisplayData(_appointment!);

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chi tiết lịch hẹn',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          _buildAppBarActionIcon(),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header với Status và ID
            _buildAppointmentHeader(displayData),
            const SizedBox(height: 16),

            // Customer Information
            _buildCustomerInfo(displayData),
            const SizedBox(height: 16),

            // Appointment Information
            _buildAppointmentInfo(displayData),
            const SizedBox(height: 16),

            // Price Information (chỉ hiển thị khi COMPLETED)
            if (_currentStatus == AppConstants.statusCompleted)
              _buildPriceInfo(displayData),

            // Notes
            _buildNotesSection(displayData),
            const SizedBox(height: 24),

            // Timeline trạng thái
            _buildStatusTimeline(displayData),
            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarActionIcon() {
    IconData icon;
    Color color;

    switch (_currentStatus) {
      case AppConstants.statusConfirmed:
        icon = Icons.event_available;
        color = Colors.blue;
        break;
      case AppConstants.statusCheckedIn:
        icon = Icons.login;
        color = Colors.orange;
        break;
      case AppConstants.statusInProgress:
        icon = Icons.play_arrow;
        color = Colors.purple;
        break;
      case AppConstants.statusCompleted:
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case AppConstants.statusCancelled:
        icon = Icons.cancel;
        color = Colors.red;
        break;
      default:
        icon = Icons.event;
        color = Colors.grey;
    }

    return IconButton(
      icon: Icon(icon, color: color),
      onPressed: () {
        _showStatusInfo(context);
      },
    );
  }

  Widget _buildAppointmentHeader(Map<String, dynamic> displayData) {
    final statusText = AppointmentUtils.getStatusText(_currentStatus);
    final statusColor = AppointmentUtils.getStatusColor(_currentStatus);
    final statusBackgroundColor =
        AppointmentUtils.getStatusBackgroundColor(_currentStatus);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor, width: 1),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Mã lịch hẹn: ${displayData['id']}',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.share, color: AppTheme.primaryColor),
          onPressed: _shareAppointmentInfo,
        ),
      ],
    );
  }

  Widget _buildCustomerInfo(Map<String, dynamic> displayData) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              const CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(AppConstants.defaultAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayData['customerName'],
                      style: AppTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayData['customerPhone'],
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayData['customerEmail'],
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.phone, color: AppTheme.primaryColor),
                    onPressed: _callCustomer,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.message,
                      color: AppTheme.primaryColor,
                    ),
                    onPressed: _messageCustomer,
                  ),
                ],
              ),
            ],
          ),
          if (_currentStatus == AppConstants.statusCompleted) const Divider(),
          if (_currentStatus == AppConstants.statusCompleted)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                'Khách hàng thân thiết - 15 lần sử dụng dịch vụ',
                style: AppTheme.labelMedium,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppointmentInfo(Map<String, dynamic> displayData) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Thông tin lịch hẹn', style: AppTheme.headlineSmall),
          const SizedBox(height: 16),
          const Divider(),
          InfoRow(
            icon: Icons.medical_services_outlined,
            label: 'Dịch vụ',
            value: displayData['service'],
          ),
          InfoRow(
            icon: Icons.person_outline,
            label: 'Chuyên viên',
            value: displayData['technician'],
          ),
          InfoRow(
            icon: Icons.meeting_room_outlined,
            label: 'Phòng',
            value: displayData['room'],
          ),
          InfoRow(
            icon: Icons.calendar_today,
            label: 'Ngày',
            value: displayData['date'],
          ),
          InfoRow(
            icon: Icons.access_time,
            label: 'Thời gian',
            value: displayData['time'],
          ),
          InfoRow(
            icon: Icons.timer_outlined,
            label: 'Thời lượng',
            value: displayData['duration'],
          ),
          InfoRow(
            icon: Icons.login,
            label: 'Check-in',
            value: displayData['checkInTime'],
          ),
          InfoRow(
            icon: Icons.logout,
            label: 'Check-out',
            value: displayData['checkOutTime'],
          ),
          const Divider(),
          InfoRow(
            icon: Icons.event_note,
            label: 'Ngày đặt lịch',
            value: displayData['createdAt'],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo(Map<String, dynamic> displayData) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Thông tin thanh toán', style: AppTheme.headlineSmall),
          const SizedBox(height: 16),
          const Divider(),
          InfoRow(
            icon: Icons.attach_money,
            label: 'Tổng tiền',
            value: displayData['price'],
            valueColor: AppTheme.successColor,
          ),
          const InfoRow(icon: Icons.discount, label: 'Giảm giá', value: '0đ'),
          const InfoRow(
            icon: Icons.payment,
            label: 'Phương thức',
            value: 'Tiền mặt',
          ),
          InfoRow(
            icon: Icons.receipt_long,
            label: 'Mã hóa đơn',
            value: 'INV-${displayData['id']}',
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(Map<String, dynamic> displayData) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ghi chú', style: AppTheme.headlineSmall),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Text(displayData['notes'], style: AppTheme.bodyMedium),
          if (_currentStatus != AppConstants.statusCompleted &&
              _currentStatus != AppConstants.statusCancelled)
            Column(
              children: [
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: CustomSmallButton(
                    text: 'Chỉnh sửa ghi chú',
                    onPressed: _editNotes,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(Map<String, dynamic> displayData) {
    final statusHistory = [
      {
        'status': 'Đã đặt lịch',
        'time': displayData['createdAt'],
        'completed': true,
      },
      {
        'status': 'Xác nhận',
        'time': displayData['createdAt'],
        'completed': _currentStatus != AppConstants.statusConfirmed,
      },
      {
        'status': 'Check-in',
        'time': _currentStatus == AppConstants.statusCheckedIn ||
                _currentStatus == AppConstants.statusInProgress ||
                _currentStatus == AppConstants.statusCompleted
            ? displayData['checkInTime']
            : 'Chờ...',
        'completed': _currentStatus != AppConstants.statusConfirmed,
      },
      {
        'status': 'Đang thực hiện',
        'time': _currentStatus == AppConstants.statusInProgress ||
                _currentStatus == AppConstants.statusCompleted
            ? '${displayData['date']} ${displayData['time'].split(' - ')[0]}'
            : 'Chờ...',
        'completed': _currentStatus == AppConstants.statusInProgress ||
            _currentStatus == AppConstants.statusCompleted,
      },
      {
        'status': 'Hoàn thành',
        'time': _currentStatus == AppConstants.statusCompleted
            ? displayData['checkOutTime']
            : 'Chờ...',
        'completed': _currentStatus == AppConstants.statusCompleted,
      },
    ];

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lịch sử trạng thái', style: AppTheme.headlineSmall),
          const SizedBox(height: 16),
          ...statusHistory.map((step) => _buildTimelineStep(step)),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(Map<String, dynamic> step) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            step['completed']
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: step['completed']
                ? AppTheme.successColor
                : AppTheme.textSecondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step['status'],
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(step['time'], style: AppTheme.labelMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    switch (_currentStatus) {
      case AppConstants.statusConfirmed:
        return Column(
          children: [
            CustomButton(
              text: 'Check-in',
              icon: Icons.login,
              onPressed: () {
                _showCheckinConfirmation(context);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Chỉnh sửa',
                    icon: Icons.edit,
                    isOutlined: true,
                    onPressed: _editAppointment,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Hủy lịch',
                    icon: Icons.cancel,
                    backgroundColor: AppTheme.errorColor,
                    onPressed: () {
                      _showCancelDialog(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        );

      case AppConstants.statusCheckedIn:
        return Column(
          children: [
            CustomButton(
              text: 'Bắt đầu dịch vụ',
              icon: Icons.play_arrow,
              onPressed: () {
                _showStartServiceConfirmation(context);
              },
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Trì hoãn 15 phút',
              icon: Icons.schedule,
              isOutlined: true,
              onPressed: _delayAppointment,
            ),
          ],
        );

      case AppConstants.statusInProgress:
        return Column(
          children: [
            CustomButton(
              text: 'Check-out & Thanh toán',
              icon: Icons.check_circle,
              backgroundColor: AppTheme.successColor,
              onPressed: () {
                _showCheckoutDialog(context);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Tạm dừng',
                    icon: Icons.pause,
                    backgroundColor: Colors.orange,
                    onPressed: () {
                      _showPauseDialog(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Thêm dịch vụ',
                    icon: Icons.add,
                    isOutlined: true,
                    onPressed: _addService,
                  ),
                ),
              ],
            ),
          ],
        );

      case AppConstants.statusCompleted:
        return Column(
          children: [
            CustomButton(
              text: 'Xem hóa đơn chi tiết',
              icon: Icons.receipt_long,
              onPressed: _viewInvoice,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Đánh giá',
                    icon: Icons.star_outline,
                    backgroundColor: Colors.purple,
                    onPressed: _rateService,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Đặt lại',
                    icon: Icons.repeat,
                    isOutlined: true,
                    onPressed: _rescheduleAppointment,
                  ),
                ),
              ],
            ),
          ],
        );

      case AppConstants.statusCancelled:
        return Column(
          children: [
            CustomButton(
              text: 'Đặt lịch hẹn mới',
              icon: Icons.schedule,
              onPressed: _createNewAppointment,
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Xem lý do hủy',
              icon: Icons.info_outline,
              isOutlined: true,
              onPressed: _viewCancellationReason,
            ),
          ],
        );

      default:
        return const SizedBox();
    }
  }

  // ========== CÁC PHƯƠNG THỨC XỬ LÝ ==========

  void _showStatusInfo(BuildContext context) {
    String statusDescription = '';
    String statusIcon = '';

    switch (_currentStatus) {
      case AppConstants.statusConfirmed:
        statusDescription =
            'Lịch hẹn đã được xác nhận và sẵn sàng cho ngày ${_appointment!.startTime}.';
        statusIcon = '✅';
        break;
      case AppConstants.statusCheckedIn:
        statusDescription = 'Khách hàng đã check-in và đang chờ dịch vụ.';
        statusIcon = '🟡';
        break;
      case AppConstants.statusInProgress:
        statusDescription = 'Dịch vụ đang được thực hiện.';
        statusIcon = '🔵';
        break;
      case AppConstants.statusCompleted:
        statusDescription = 'Dịch vụ đã hoàn thành. Hóa đơn đã được tạo.';
        statusIcon = '🟢';
        break;
      case AppConstants.statusCancelled:
        statusDescription = 'Lịch hẹn đã bị hủy.';
        statusIcon = '🔴';
        break;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Text(statusIcon),
            const SizedBox(width: 8),
            Text('Trạng thái: ${_getStatusText(_currentStatus)}'),
          ],
        ),
        content: Text(statusDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showCheckinConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận Check-in'),
        content: const Text(
          'Xác nhận khách hàng đã đến và sẵn sàng cho dịch vụ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(AppConstants.statusCheckedIn);
            },
            child: const Text('Xác nhận Check-in'),
          ),
        ],
      ),
    );
  }

  void _showStartServiceConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bắt đầu dịch vụ'),
        content: const Text('Bắt đầu dịch vụ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateStatus(AppConstants.statusInProgress);
            },
            child: const Text('Bắt đầu ngay'),
          ),
        ],
      ),
    );
  }

  void _delayAppointment() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã trì hoãn lịch hẹn 15 phút'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _addService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm dịch vụ'),
        content: const Text('Chọn dịch vụ bổ sung:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã thêm dịch vụ bổ sung'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  // ✅ SỬA: Sử dụng mock function để update notes
  void _editNotes() {
    final TextEditingController notesController = TextEditingController(
      text: _appointment!.notes ?? 'Khách hàng đã đặt lịch trước.',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chỉnh sửa ghi chú'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(
            hintText: 'Nhập ghi chú...',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              // ✅ SỬA: Sử dụng mock function thay vì API
              final provider = Provider.of<AppointmentProvider>(
                context,
                listen: false,
              );
              provider.updateMockNotes(
                  widget.appointmentId, notesController.text);

              setState(() {
                _appointment!.notes = notesController.text;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã cập nhật ghi chú'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  void _messageCustomer() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gửi tin nhắn'),
        content: const Text('Gửi tin nhắn SMS/Email cho khách hàng?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã gửi tin nhắn cho khách hàng'),
                  backgroundColor: AppTheme.primaryColor,
                ),
              );
            },
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }

  void _createNewAppointment() {
    final provider = Provider.of<AppointmentProvider>(context, listen: false);
    provider.createMockAppointment();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã tạo lịch hẹn mới'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _viewCancellationReason() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lý do hủy lịch'),
        content: Text(_appointment?.notes ??
            'Khách hàng thông báo bận công việc đột xuất.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.primaryColor),
                title: const Text('Chỉnh sửa lịch hẹn'),
                onTap: () {
                  Navigator.pop(context);
                  _editAppointment();
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: AppTheme.primaryColor),
                title: const Text('Xem hồ sơ khách hàng'),
                onTap: () {
                  Navigator.pop(context);
                  _viewCustomerProfile();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.history,
                  color: AppTheme.primaryColor,
                ),
                title: const Text('Lịch sử cuộc hẹn'),
                onTap: () {
                  Navigator.pop(context);
                  _viewAppointmentHistory();
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: AppTheme.primaryColor),
                title: const Text('Chia sẻ thông tin'),
                onTap: () {
                  Navigator.pop(context);
                  _shareAppointmentInfo();
                },
              ),
              if (_currentStatus != AppConstants.statusCompleted &&
                  _currentStatus != AppConstants.statusCancelled)
                ListTile(
                  leading: const Icon(
                    Icons.notifications,
                    color: AppTheme.primaryColor,
                  ),
                  title: const Text('Gửi nhắc nhở'),
                  onTap: _sendReminder,
                ),
              ListTile(
                leading: const Icon(Icons.print, color: AppTheme.primaryColor),
                title: const Text('In thông tin'),
                onTap: _printAppointmentInfo,
              ),
              if (_currentStatus != AppConstants.statusCompleted &&
                  _currentStatus != AppConstants.statusCancelled)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Xóa lịch hẹn',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _showDeleteConfirmation(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa lịch hẹn'),
        content: const Text('Bạn có chắc chắn muốn xóa lịch hẹn này?'),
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
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa lịch hẹn'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hủy lịch hẹn'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bạn có chắc chắn muốn hủy lịch hẹn này?'),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: 'Lý do hủy',
                  border: OutlineInputBorder(),
                  hintText: 'Nhập lý do hủy lịch hẹn...',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
            ElevatedButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Vui lòng nhập lý do hủy!'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                  return;
                }

                Navigator.pop(context);
                _updateStatus(AppConstants.statusCancelled);

                // Cập nhật notes với lý do hủy
                final provider =
                    Provider.of<AppointmentProvider>(context, listen: false);
                provider.updateMockNotes(widget.appointmentId,
                    '${_appointment?.notes ?? ''}\n\nLý do hủy: ${reasonController.text}');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
              ),
              child: const Text('Xác nhận hủy'),
            ),
          ],
        );
      },
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Check-out & Thanh toán'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hoàn tất dịch vụ và chuyển sang thanh toán?'),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Tổng thanh toán'),
                trailing: Text(
                  _formatPrice(_appointment?.servicePrice ?? 0),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _updateStatus(AppConstants.statusCompleted);
              },
              child: const Text('Xác nhận thanh toán'),
            ),
          ],
        );
      },
    );
  }

  void _showPauseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tạm dừng dịch vụ'),
          content: const Text('Tạm dừng dịch vụ hiện tại?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dịch vụ đã được tạm dừng'),
                    backgroundColor: Colors.orange,
                  ),
                );
              },
              child: const Text('Tạm dừng'),
            ),
          ],
        );
      },
    );
  }

  // Các hàm xử lý sự kiện
  void _editAppointment() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAppointmentScreen(
          appointmentId: widget.appointmentId,
        ),
      ),
    ).then((_) {
      // Reload data khi quay lại
      _loadAppointmentData();
    });
  }

  void _viewCustomerProfile() {
    print('Chuyển đến hồ sơ khách hàng');
  }

  void _viewAppointmentHistory() {
    print('Xem lịch sử lịch hẹn');
  }

  void _shareAppointmentInfo() {
    print('Chia sẻ thông tin lịch hẹn');
  }

  void _viewInvoice() {
    print('Xem hóa đơn');
  }

  void _rateService() {
    print('Đánh giá dịch vụ');
  }

  void _rescheduleAppointment() {
    print('Đặt lại lịch hẹn');
  }

  void _callCustomer() {
    final displayData = _convertToDisplayData(_appointment!);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gọi điện'),
        content: Text(
          'Gọi cho ${displayData['customerName']} - ${displayData['customerPhone']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Thực hiện gọi điện
            },
            child: const Text('Gọi ngay'),
          ),
        ],
      ),
    );
  }

  void _sendReminder() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã gửi nhắc nhở cho khách hàng'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  void _printAppointmentInfo() {
    print('In thông tin lịch hẹn');
  }
}

// Extension để hỗ trợ các phương thức tiện ích
class _AppointmentDetailScreenExtensions {
  static String formatAppointmentId(int id) {
    return 'APT${id.toString().padLeft(3, '0')}';
  }

  static String getStatusDisplayText(String status) {
    switch (status) {
      case AppConstants.statusConfirmed:
        return 'Đã xác nhận';
      case AppConstants.statusCheckedIn:
        return 'Đã check-in';
      case AppConstants.statusInProgress:
        return 'Đang thực hiện';
      case AppConstants.statusCompleted:
        return 'Đã hoàn thành';
      case AppConstants.statusCancelled:
        return 'Đã hủy';
      default:
        return status;
    }
  }

  static Color getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusConfirmed:
        return Colors.blue;
      case AppConstants.statusCheckedIn:
        return Colors.orange;
      case AppConstants.statusInProgress:
        return Colors.purple;
      case AppConstants.statusCompleted:
        return Colors.green;
      case AppConstants.statusCancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

// ignore: unused_element
  static IconData getStatusIcon(String status) {
    switch (status) {
      case AppConstants.statusConfirmed:
        return Icons.event_available;
      case AppConstants.statusCheckedIn:
        return Icons.login;
      case AppConstants.statusInProgress:
        return Icons.play_arrow;
      case AppConstants.statusCompleted:
        return Icons.check_circle;
      case AppConstants.statusCancelled:
        return Icons.cancel;
      default:
        return Icons.event;
    }
  }
}

// Widget cho badge trạng thái
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = _AppointmentDetailScreenExtensions.getStatusColor(
      status,
    );
    final String text = _AppointmentDetailScreenExtensions.getStatusDisplayText(
      status,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

// Widget cho hàng thông tin
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                color: valueColor ?? AppTheme.textPrimary,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Small Button
class CustomSmallButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isOutlined;

  const CustomSmallButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isOutlined ? Colors.transparent : AppTheme.primaryColor,
        foregroundColor: isOutlined ? AppTheme.primaryColor : Colors.white,
        side: isOutlined
            ? const BorderSide(color: AppTheme.primaryColor)
            : BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
