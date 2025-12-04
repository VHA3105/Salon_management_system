import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../Bills/billListScreen.dart';
import '../shift_attendance/shift_attendance_service.dart';
import '../salary/SalaryModuleScreen.dart';
import '../salary/SalaryConfigScreen.dart';
import '../Notifications/services/notification_service.dart';
import '../Notifications/models/notification_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 24),
            _buildStatisticsSection(),
            const SizedBox(height: 24),
            _buildQuickActionsSection(context),
            const SizedBox(height: 24),
            _buildRecentActivitiesSection(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ==================== APP BAR ====================
  AppBar _buildAppBar() {
    final notificationService = NotificationService.instance;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.black),
        onPressed: () {
          // Open drawer
        },
      ),
      title: const Text(
        'Dashboard',
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      centerTitle: false,
      actions: [
        // Notification bell with badge
        ValueListenableBuilder<int>(
          valueListenable: notificationService.unreadCountNotifier,
          builder: (context, unreadCount, _) {
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.black),
                  onPressed: () {
                    Navigator.pushNamed(context, '/notifications');
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ==================== WELCOME CARD ====================
  Widget _buildWelcomeCard() {
    return const CustomCard(
      color: AppTheme.primaryColor,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chào mừng trở lại!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Hôm nay: 18/10/2025',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.calendar_today,
            color: Colors.white,
            size: 48,
          ),
        ],
      ),
    );
  }

  // ==================== STATISTICS SECTION ====================
  Widget _buildStatisticsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tổng quan hôm nay',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Lịch hẹn',
                '12',
                Icons.calendar_today,
                AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Tổng khách hàng',
                '45',
                Icons.people,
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
                'Doanh thu',
                '15.5M',
                Icons.attach_money,
                AppTheme.warningColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Hoàn thành',
                '8',
                Icons.check_circle,
                AppTheme.infoColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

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
                  color: color.withAlpha(26),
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
          Text(
            label,
            style: AppTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  // ==================== QUICK ACTIONS SECTION ====================
  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Truy cập nhanh',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          children: [
            // Nhóm 1: Quản lý kinh doanh
            _buildQuickActionButton(
              context,
              'Booking',
              Icons.calendar_month,
              AppTheme.primaryColor,
              _handleBookingAction,
            ),
            _buildQuickActionButton(
              context,
              'Khách hàng',
              Icons.person_add,
              AppTheme.successColor,
              _handleCustomerAction,
            ),
            _buildQuickActionButton(
              context,
              'Thanh toán',
              Icons.payment,
              AppTheme.warningColor,
              _handlePaymentAction,
            ),

            // Nhóm 2: Báo cáo & Dịch vụ
            _buildQuickActionButton(
              context,
              'Báo cáo',
              Icons.analytics,
              AppTheme.infoColor,
              _handleReportAction,
            ),
            _buildQuickActionButton(
              context,
              'Dịch vụ',
              Icons.design_services,
              Colors.purple,
              _handleServiceAction,
            ),
            _buildQuickActionButton(
              context,
              'Phòng',
              Icons.meeting_room,
              Colors.blueGrey,
              _handleRoomAction,
            ),

            // Nhóm 3: Tài chính
            _buildQuickActionButton(
              context,
              'Tính lương',
              Icons.design_services,
              Colors.purple,
              _handleSalaryCalculationAction,
            ),
            _buildQuickActionButton(
              context,
              'Két tiền',
              Icons.account_balance_wallet,
              Colors.teal,
              _handleCashAction,
            ),
            _buildQuickActionButton(
              context,
              'Cấu hình lương',
              Icons.settings,
              Colors.blueGrey,
              _handleSalaryConfigAction,
            ),

            // Nhóm 4: Quản lý ca làm
            _buildQuickActionButton(
              context,
              'Điểm danh',
              Icons.how_to_reg,
              Colors.green,
              _handleAttendanceAction,
            ),
            _buildQuickActionButton(
              context,
              'Quản lý ca',
              Icons.schedule,
              Colors.indigo,
              _handleShiftManagementAction,
            ),
            _buildQuickActionButton(
              context,
              'Xếp ca',
              Icons.assignment_ind,
              Colors.deepOrange,
              _handleShiftAssignmentAction,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    Future<void> Function(BuildContext) onPressed,
  ) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(15),
          ),
          child: IconButton(
            icon: _buildQuickActionIcon(label, icon, color),
            onPressed: () => onPressed(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickActionIcon(String label, IconData icon, Color color) {
    if (label == 'Điểm danh') {
      final service = ShiftAttendanceService.instance;
      return Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          if (service.isCheckedIn)
            Positioned(
              right: 0,
              top: 4,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
        ],
      );
    }
    return Icon(icon, color: color, size: 28);
  }

  // ==================== RECENT ACTIVITIES SECTION ====================
  Widget _buildRecentActivitiesSection() {
    final notificationService = NotificationService.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Hoạt động gần đây',
          style: AppTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<NotificationModel>>(
          valueListenable: notificationService.notificationStream,
          builder: (context, notifications, _) {
            if (notifications.isEmpty) {
              return CustomCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 48,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Không có hoạt động gần đây',
                          style: AppTheme.bodyMedium.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Show last 3 activities
            final recentActivities = notifications.take(3).toList();

            return Column(
              children: List.generate(
                recentActivities.length,
                (index) {
                  final notification = recentActivities[index];
                  return Column(
                    children: [
                      _buildActivityItem(
                        notification.title,
                        notification.subtitle,
                        notification.formattedTime,
                        notification.icon,
                        notification.color,
                      ),
                      if (index < recentActivities.length - 1)
                        const SizedBox(height: 12),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String time,
    IconData icon,
    Color color,
  ) {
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
              color: color.withAlpha(26),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AppTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // ==================== ACTION HANDLERS ====================

  // Nhóm 1: Quản lý kinh doanh
  Future<void> _handleBookingAction(BuildContext context) async {
    Navigator.pushNamed(context, '/booking-list');
  }

  Future<void> _handleCustomerAction(BuildContext context) async {
    Navigator.pushNamed(context, '/customer-list');
  }

  Future<void> _handlePaymentAction(BuildContext context) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BillListScreen(),
      ),
    );
  }

  // Nhóm 2: Báo cáo & Dịch vụ
  Future<void> _handleReportAction(BuildContext context) async {
    Navigator.pushNamed(context, '/report-list');
  }

  Future<void> _handleServiceAction(BuildContext context) async {
    Navigator.pushNamed(context, '/catalog-service-list');
  }

  Future<void> _handleRoomAction(BuildContext context) async {
    Navigator.pushNamed(context, '/catalog-room-list');
  }

  // Nhóm 3: Tài chính
  Future<void> _handleSalaryCalculationAction(BuildContext context) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SalaryModuleScreen(),
      ),
    );
  }

  Future<void> _handleCashAction(BuildContext context) async {
    Navigator.pushNamed(context, '/cash-main');
  }

  Future<void> _handleSalaryConfigAction(BuildContext context) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SalaryConfigScreen(),
      ),
    );
  }

  // Nhóm 4: Quản lý ca làm
  Future<void> _handleAttendanceAction(BuildContext context) async {
    final service = ShiftAttendanceService.instance;
    final isCheckedIn = service.isCheckedIn;
    final actionLabel = isCheckedIn ? 'Check-out' : 'Check-in';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Bạn có chắc muốn $actionLabel không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Đang xử lý...')),
      );
      final result = await service.toggleAttendance('');
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(result)));
    }
  }

  Future<void> _handleShiftManagementAction(BuildContext context) async {
    Navigator.pushNamed(context, '/shift-list');
  }

  Future<void> _handleShiftAssignmentAction(BuildContext context) async {
    Navigator.pushNamed(context, '/shift-assignment');
  }
}
