import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/common_widgets.dart';

class AppointmentDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? appointmentData; // THÊM parameter này

  const AppointmentDetailScreen({
    Key? key,
    this.appointmentData, // THÊM parameter này
  }) : super(key: key);

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  String _currentStatus = AppConstants.statusConfirmed;
  late Map<String, dynamic> _appointment;

  @override
  void initState() {
    super.initState();
    // SỬ DỤNG dữ liệu từ widget.appointmentData
    _appointment = widget.appointmentData ?? _getDefaultAppointmentData();
    _currentStatus = _appointment['status'] ?? AppConstants.statusConfirmed;
  }

  Map<String, dynamic> _getDefaultAppointmentData() {
    return {
      'id': 'APT001',
      'customerName': 'John Doe',
      'customerPhone': '(239) 555-0108',
      'customerEmail': 'john.doe@email.com',
      'service': 'Haircut & Styling',
      'technician': 'Ms. Sarah',
      'room': 'Room B',
      'date': '15/10/2025',
      'time': '08:00 - 09:30',
      'duration': '90 phút',
      'price': '\$45.00',
      'notes':
          'Khách hàng yêu cầu chuyên viên có kinh nghiệm. Đã book trước 2 tuần.',
      'status': AppConstants.statusConfirmed,
      'createdAt': '01/10/2025',
    };
  }

  @override
  Widget build(BuildContext context) {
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
          'Appointment Details',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          // Hiển thị icon khác nhau tùy trạng thái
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
            _buildAppointmentHeader(),
            const SizedBox(height: 16),

            // Customer Information
            _buildCustomerInfo(),
            const SizedBox(height: 16),

            // Appointment Information
            _buildAppointmentInfo(),
            const SizedBox(height: 16),

            // Price Information (chỉ hiển thị khi COMPLETED)
            if (_currentStatus == AppConstants.statusCompleted)
              _buildPriceInfo(),

            // Notes
            _buildNotesSection(),
            const SizedBox(height: 24),

            // Timeline trạng thái
            _buildStatusTimeline(),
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

  Widget _buildAppointmentHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusBadge(status: _currentStatus),
              const SizedBox(height: 8),
              Text(
                'Mã lịch hẹn: ${_appointment['id']}',
                style: AppTheme.bodyMedium!.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Nút chia sẻ nhanh
        IconButton(
          icon: const Icon(Icons.share, color: AppTheme.primaryColor),
          onPressed: _shareAppointmentInfo,
        ),
      ],
    );
  }

  Widget _buildCustomerInfo() {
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
                      _appointment['customerName'],
                      style: AppTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _appointment['customerPhone'],
                      style: AppTheme.bodyMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _appointment['customerEmail'],
                      style: AppTheme.bodyMedium!.copyWith(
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
                    icon:
                        const Icon(Icons.message, color: AppTheme.primaryColor),
                    onPressed: _messageCustomer,
                  ),
                ],
              ),
            ],
          ),
          // Thông tin bổ sung khi cần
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

  Widget _buildAppointmentInfo() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin lịch hẹn',
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Divider(),
          InfoRow(
            icon: Icons.medical_services_outlined,
            label: 'Dịch vụ',
            value: _appointment['service'],
          ),
          InfoRow(
            icon: Icons.person_outline,
            label: 'Chuyên viên',
            value: _appointment['technician'],
          ),
          InfoRow(
            icon: Icons.meeting_room_outlined,
            label: 'Phòng',
            value: _appointment['room'],
          ),
          InfoRow(
            icon: Icons.calendar_today,
            label: 'Ngày',
            value: _appointment['date'],
          ),
          InfoRow(
            icon: Icons.access_time,
            label: 'Thời gian',
            value: _appointment['time'],
          ),
          InfoRow(
            icon: Icons.timer_outlined,
            label: 'Thời lượng',
            value: _appointment['duration'],
          ),
          // Hiển thị thông tin đặt lịch
          const Divider(),
          InfoRow(
            icon: Icons.event_note,
            label: 'Ngày đặt lịch',
            value: _appointment['createdAt'],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin thanh toán',
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Divider(),
          InfoRow(
            icon: Icons.attach_money,
            label: 'Tổng tiền',
            value: _appointment['price'],
            valueColor: AppTheme.successColor,
          ),
          InfoRow(
            icon: Icons.discount,
            label: 'Giảm giá',
            value: '\$5.00',
          ),
          InfoRow(
            icon: Icons.payment,
            label: 'Phương thức',
            value: 'Credit Card',
          ),
          InfoRow(
            icon: Icons.receipt_long,
            label: 'Mã hóa đơn',
            value: 'INV-${_appointment['id']}',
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
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            _appointment['notes'],
            style: AppTheme.bodyMedium,
          ),
          // Cho phép chỉnh sửa ghi chú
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

  Widget _buildStatusTimeline() {
    final statusHistory = [
      {'status': 'Đã đặt lịch', 'time': '01/10/2025 14:30', 'completed': true},
      {'status': 'Xác nhận', 'time': '01/10/2025 14:35', 'completed': true},
      {
        'status': 'Check-in',
        'time': _currentStatus == AppConstants.statusCheckedIn ||
                _currentStatus == AppConstants.statusInProgress ||
                _currentStatus == AppConstants.statusCompleted
            ? '15/10/2025 08:00'
            : 'Chờ...',
        'completed': _currentStatus != AppConstants.statusConfirmed
      },
      {
        'status': 'Đang thực hiện',
        'time': _currentStatus == AppConstants.statusInProgress ||
                _currentStatus == AppConstants.statusCompleted
            ? '15/10/2025 08:15'
            : 'Chờ...',
        'completed': _currentStatus == AppConstants.statusInProgress ||
            _currentStatus == AppConstants.statusCompleted
      },
      {
        'status': 'Hoàn thành',
        'time': _currentStatus == AppConstants.statusCompleted
            ? '15/10/2025 09:30'
            : 'Chờ...',
        'completed': _currentStatus == AppConstants.statusCompleted
      },
    ];

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lịch sử trạng thái',
            style: AppTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          ...statusHistory.map((step) => _buildTimelineStep(step)).toList(),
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
                  style: AppTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  step['time'],
                  style: AppTheme.labelMedium,
                ),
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
                /*   children: [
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
              ],*/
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

  // ========== CÁC PHƯƠNG THỨC XỬ LÝ MỚI ==========

  void _showStatusInfo(BuildContext context) {
    String statusDescription = '';
    String statusIcon = '';

    switch (_currentStatus) {
      case AppConstants.statusConfirmed:
        statusDescription =
            'Lịch hẹn đã được xác nhận và sẵn sàng cho ngày ${_appointment['date']}.';
        statusIcon = '✅';
        break;
      case AppConstants.statusCheckedIn:
        statusDescription = 'Khách hàng đã check-in và đang chờ dịch vụ.';
        statusIcon = '🟡';
        break;
      case AppConstants.statusInProgress:
        statusDescription =
            'Dịch vụ đang được thực hiện bởi ${_appointment['technician']}.';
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

  void _showCheckinConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận Check-in'),
        content:
            const Text('Xác nhận khách hàng đã đến và sẵn sàng cho dịch vụ?'),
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
        content: Text(
            'Bắt đầu dịch vụ ${_appointment['service']} với ${_appointment['technician']}?'),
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

  void _editNotes() {
    final TextEditingController notesController = TextEditingController(
      text: _appointment['notes'],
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
              setState(() {
                _appointment['notes'] = notesController.text;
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
    // Logic gửi tin nhắn cho khách hàng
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
              // Gửi tin nhắn
            },
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }

  void _createNewAppointment() {
    // Tạo lịch hẹn mới từ thông tin khách hàng hiện tại
    print('Tạo lịch hẹn mới cho ${_appointment['customerName']}');
  }

  void _viewCancellationReason() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lý do hủy lịch'),
        content: const Text('Khách hàng thông báo bận công việc đột xuất.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  // ========== CÁC PHƯƠNG THỨC CÓ SẴN (GIỮ NGUYÊN) ==========

  void _updateStatus(String newStatus) {
    setState(() {
      _currentStatus = newStatus;
      _appointment['status'] = newStatus;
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

  void _callCustomer() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gọi điện'),
        content: Text(
            'Gọi cho ${_appointment['customerName']} - ${_appointment['customerPhone']}?'),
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
                leading:
                    const Icon(Icons.history, color: AppTheme.primaryColor),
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
                  leading: const Icon(Icons.notifications,
                      color: AppTheme.primaryColor),
                  title: const Text('Gửi nhắc nhở'),
                  onTap: _sendReminder,
                ),
              ListTile(
                leading: const Icon(Icons.print, color: AppTheme.primaryColor),
                title: const Text('In thông tin'),
                onTap: _printAppointmentInfo,
              ),
            ],
          ),
        );
      },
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

                // Ghi log lý do hủy
                print('Lý do hủy: ${reasonController.text}');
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
                  _appointment['price'],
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
    print('Chuyển đến màn hình chỉnh sửa lịch hẹn');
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
