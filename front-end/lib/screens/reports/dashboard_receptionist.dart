import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';

class ReceptionistDashboardScreen extends StatelessWidget {
  const ReceptionistDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {
            // Mở Drawer hoặc menu tùy chọn
          },
        ),
        title: const Text(
          'Dashboard Lễ Tân',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {
              // Chuyển đến trang thông báo
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            CustomCard(
              color: AppTheme.primaryColor,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage:
                        AssetImage('assets/images/receptionist.png'),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Xin chào, Linh 👋',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ca sáng • Hôm nay: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Statistics Section
            const Text('Tổng quan hôm nay', style: AppTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Tổng lịch hẹn',
                    '18',
                    Icons.calendar_today,
                    AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Đã Check-in',
                    '12',
                    Icons.login,
                    AppTheme.successColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Đang chờ',
                    '4',
                    Icons.hourglass_bottom,
                    AppTheme.warningColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Hoàn tất',
                    '2',
                    Icons.check_circle,
                    AppTheme.infoColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Appointment List
            const Text('Lịch hẹn hôm nay', style: AppTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildAppointmentItem(
              'Nguyễn Thị A',
              '9:00 - Gội đầu dưỡng sinh',
              'Chờ check-in',
              AppTheme.warningColor,
            ),
            const SizedBox(height: 12),
            _buildAppointmentItem(
              'Lê Văn B',
              '10:30 - Cắt tóc nam',
              'Đã check-in',
              AppTheme.successColor,
            ),
            const SizedBox(height: 12),
            _buildAppointmentItem(
              'Trần Thị C',
              '11:00 - Chăm sóc da mặt',
              'Đang thực hiện',
              AppTheme.infoColor,
            ),
            const SizedBox(height: 24),

            // Room & Technician Status
            const Text('Tình trạng phòng & kỹ thuật viên',
                style: AppTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildRoomStatusItem('Phòng 1', 'Lan Anh - Đang phục vụ', true),
            const SizedBox(height: 12),
            _buildRoomStatusItem('Phòng 2', 'Trống', false),
            const SizedBox(height: 24),

            // Quick Actions
            const Text('Truy cập nhanh', style: AppTheme.headlineSmall),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildQuickActionButton(
                  context,
                  'Đặt lịch',
                  Icons.add_circle_outline,
                  AppTheme.primaryColor,
                  '/booking-calendar',
                ),
                _buildQuickActionButton(
                  context,
                  'Thanh toán',
                  Icons.payment,
                  AppTheme.warningColor,
                  '/payment',
                ),
                _buildQuickActionButton(
                  context,
                  'Khách hàng',
                  Icons.people,
                  AppTheme.successColor,
                  '/customers',
                ),
                _buildQuickActionButton(
                  context,
                  'Báo cáo',
                  Icons.analytics,
                  AppTheme.infoColor,
                  '/financial-report',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Activities
            const Text('Hoạt động gần đây', style: AppTheme.headlineSmall),
            const SizedBox(height: 16),
            _buildActivityItem(
              'Khách Hương check-in',
              'Gội đầu dưỡng sinh - 09:05',
              Icons.login,
              AppTheme.successColor,
            ),
            const SizedBox(height: 12),
            _buildActivityItem(
              'Khách Bảo hủy lịch',
              'Cắt tóc - 11:00',
              Icons.cancel,
              AppTheme.warningColor,
            ),
            const SizedBox(height: 12),
            _buildActivityItem(
              'Khách Linh thanh toán',
              'Facial - 2,500,000 VND',
              Icons.check_circle,
              AppTheme.infoColor,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // =============== COMPONENTS ===============

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.trending_up, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildAppointmentItem(
      String customer, String service, String status, Color color) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            width: 5,
            height: 60,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer,
                    style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold, color: Colors.black)),
                const SizedBox(height: 4),
                Text(service, style: AppTheme.bodyMedium),
              ],
            ),
          ),
          Text(
            status,
            style: AppTheme.bodySmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomStatusItem(String room, String status, bool active) {
    return CustomCard(
      child: Row(
        children: [
          Icon(
            active ? Icons.meeting_room : Icons.meeting_room_outlined,
            color: active ? AppTheme.primaryColor : AppTheme.textSecondary,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room,
                    style: AppTheme.bodyLarge
                        .copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(status, style: AppTheme.bodyMedium),
              ],
            ),
          ),
          if (active)
            const Icon(Icons.check_circle, color: AppTheme.successColor)
          else
            const Icon(Icons.circle_outlined, color: AppTheme.textSecondary),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(BuildContext context, String label,
      IconData icon, Color color, String route) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 28),
            onPressed: () {
              Navigator.pushNamed(context, route);
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActivityItem(
      String title, String subtitle, IconData icon, Color color) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTheme.bodyLarge
                        .copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
