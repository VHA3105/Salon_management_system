import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/common_widgets.dart';

class AppointmentDetailScreen extends StatefulWidget {
  const AppointmentDetailScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  String _currentStatus = AppConstants.statusConfirmed;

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
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.black),
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge
            StatusBadge(status: _currentStatus),
            const SizedBox(height: 16),

            // Customer Information
            CustomCard(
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
                        backgroundImage:
                            NetworkImage(AppConstants.defaultAvatar),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'John Doe',
                              style: AppTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '(239) 555-0108',
                              style: AppTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.phone,
                            color: AppTheme.primaryColor),
                        onPressed: () {
                          // Call customer
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Appointment Information
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Thông tin lịch hẹn',
                    style: AppTheme.headlineSmall,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  InfoRow(
                    icon: Icons.medical_services_outlined,
                    label: 'Dịch vụ',
                    value: 'Haircut & Styling',
                  ),
                  InfoRow(
                    icon: Icons.person_outline,
                    label: 'Chuyên viên',
                    value: 'Ms. Sarah',
                  ),
                  InfoRow(
                    icon: Icons.meeting_room_outlined,
                    label: 'Phòng',
                    value: 'Room B',
                  ),
                  InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Ngày',
                    value: '15/10/2025',
                  ),
                  InfoRow(
                    icon: Icons.access_time,
                    label: 'Thời gian',
                    value: '08:00 - 09:30',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            CustomCard(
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
                    'Khách hàng yêu cầu chuyên viên có kinh nghiệm. Đã book trước 2 tuần.',
                    style: AppTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            if (_currentStatus == AppConstants.statusConfirmed) ...[
              CustomButton(
                text: 'Check-in',
                icon: Icons.login,
                onPressed: () {
                  _updateStatus(AppConstants.statusCheckedIn);
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Hủy lịch hẹn',
                icon: Icons.cancel,
                backgroundColor: AppTheme.errorColor,
                onPressed: () {
                  _showCancelDialog(context);
                },
              ),
            ] else if (_currentStatus == AppConstants.statusCheckedIn) ...[
              CustomButton(
                text: 'Bắt đầu dịch vụ',
                icon: Icons.play_arrow,
                onPressed: () {
                  _updateStatus(AppConstants.statusInProgress);
                },
              ),
            ] else if (_currentStatus == AppConstants.statusInProgress) ...[
              CustomButton(
                text: 'Check-out',
                icon: Icons.check_circle,
                backgroundColor: AppTheme.successColor,
                onPressed: () {
                  _showCheckoutDialog(context);
                },
              ),
            ] else if (_currentStatus == AppConstants.statusCompleted) ...[
              CustomButton(
                text: 'Xem hóa đơn',
                icon: Icons.receipt,
                onPressed: () {
                  // View invoice
                },
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _updateStatus(String newStatus) {
    setState(() {
      _currentStatus = newStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trạng thái đã được cập nhật')),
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
                  // Navigate to edit
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: AppTheme.primaryColor),
                title: const Text('Xem hồ sơ khách hàng'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to customer profile
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.history, color: AppTheme.primaryColor),
                title: const Text('Lịch sử cuộc hẹn'),
                onTap: () {
                  Navigator.pop(context);
                  // View history
                },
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
                Navigator.pop(context);
                _updateStatus(AppConstants.statusCancelled);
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
          title: const Text('Check-out'),
          content: const Text('Hoàn tất dịch vụ và tạo hóa đơn?'),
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
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }
}
