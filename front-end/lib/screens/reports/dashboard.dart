import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../Bills/billListScreen.dart';
import '../shift_attendance/shift_attendance_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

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
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {
              // Navigate to notifications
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
            const CustomCard(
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
            ),
            const SizedBox(height: 24),

            // Statistics Grid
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
            const SizedBox(height: 24),

            // Quick Actions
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
                _buildQuickActionButton(
                  context,
                  'Booking',
                  Icons.calendar_month,
                  AppTheme.primaryColor,
                ),
                _buildQuickActionButton(
                  context,
                  'Khách hàng',
                  Icons.person_add,
                  AppTheme.successColor,
                ),
                _buildQuickActionButton(
                  context,
                  'Thanh toán',
                  Icons.payment,
                  AppTheme.warningColor,
                ),
                _buildQuickActionButton(
                  context,
                  'Báo cáo',
                  Icons.analytics,
                  AppTheme.infoColor,
                ),

                _buildQuickActionButton(
                  context,
                  'Dịch vụ',
                  Icons.design_services,
                  Colors.purple,
                ),

                _buildQuickActionButton(
                  context,
                  'Tính lương',
                  Icons.design_services,
                  Colors.purple,
                ),

                _buildQuickActionButton(
                  context,
                  'Phòng',
                  Icons.meeting_room,
                  Colors.blueGrey,
                ),
                _buildQuickActionButton(
                  context,
                  'Két tiền',
                  Icons.account_balance_wallet,
                  Colors.teal,
                ),
                _buildQuickActionButton(
                  context,
                  'Điểm danh',
                  Icons.how_to_reg,
                  Colors.green,
                ),
                // Thêm nút Xếp ca
                _buildQuickActionButton(
                  context,
                  'Quản lý ca',
                  Icons.schedule,
                  Colors.indigo,
                ),
                _buildQuickActionButton(
                  context,
                  'Xếp ca',
                  Icons.assignment_ind,
                  Colors.deepOrange,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Recent Activities
            const Text(
              'Hoạt động gần đây',
              style: AppTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              'Check-in thành công',
              'Nguyễn Văn A - Haircut Service',
              '10:30 AM',
              Icons.login,
              AppTheme.successColor,
            ),
            const SizedBox(height: 12),
            _buildActivityItem(
              'Lịch hẹn mới',
              'Trần Thị B - Spa Treatment',
              '09:15 AM',
              Icons.calendar_today,
              AppTheme.primaryColor,
            ),
            const SizedBox(height: 12),
            _buildActivityItem(
              'Thanh toán hoàn tất',
              'Lê Văn C - 2,500,000 VND',
              '08:45 AM',
              Icons.check_circle,
              AppTheme.infoColor,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final service = ShiftAttendanceService.instance;
          final isCheckedIn = service.isCheckedIn;
          final actionLabel = isCheckedIn ? 'Kết thúc ca' : 'Vào ca';
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Xác nhận'),
              content: Text('Bạn có chắc muốn $actionLabel không?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Hủy')),
                TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Xác nhận')),
              ],
            ),
          );
          if (confirmed != true) return;
          final messenger = ScaffoldMessenger.of(context);
          messenger
              .showSnackBar(const SnackBar(content: Text('Đang xử lý...')));
          final res = await service.toggleAttendance('');
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(SnackBar(content: Text(res)));
          // force rebuild to update badge
          (context as Element).markNeedsBuild();
        },
        backgroundColor: AppTheme.primaryColor,
        icon: Icon(ShiftAttendanceService.instance.isCheckedIn
            ? Icons.logout
            : Icons.how_to_reg),
        label: const Text('Điểm danh'),
      ),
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

  Widget _buildQuickActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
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
            icon: (() {
              final service = ShiftAttendanceService.instance;
              if (label == 'Điểm danh') {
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
                              border:
                                  Border.all(color: Colors.white, width: 1.5)),
                        ),
                      ),
                  ],
                );
              }
              return Icon(icon, color: color, size: 28);
            })(),
            onPressed: () async {
              debugPrint("➡️ Đã nhấn: $label");

              switch (label) {
                case 'Dịch vụ':
                  Navigator.pushNamed(context, '/catalog-service-list');
                  break;

                case 'Tính lương':
                  Navigator.pushNamed(context, '/catalog-service-list');
                  break;

                case 'Phòng':
                  Navigator.pushNamed(context, '/catalog-room-list');
                  break;
                case 'Khách hàng':
                  Navigator.pushNamed(context, '/customer-list');
                  break;
                case 'Booking':
                  Navigator.pushNamed(context, '/booking-list');
                  break;
                case 'Thanh toán':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BillListScreen(),
                    ),
                  );
                  break;

                case 'Báo cáo':
                  Navigator.pushNamed(context, '/report-list');
                  break;

                case 'Két tiền':
                  Navigator.pushNamed(context, '/cash-main');
                  break;

                case 'Quản lý ca':
                  Navigator.pushNamed(context, '/shift-list');
                  break;
                case 'Xếp ca':
                  Navigator.pushNamed(context, '/shift-assignment');
                  break;
                case 'Điểm danh':
                  // Show confirmation depending on current mock state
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
                            child: const Text('Hủy')),
                        TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Xác nhận')),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    final messenger = ScaffoldMessenger.of(context);
                    messenger.showSnackBar(
                        const SnackBar(content: Text('Đang xử lý...')));
                    final result = await service.toggleAttendance('');
                    messenger.hideCurrentSnackBar();
                    messenger.showSnackBar(SnackBar(content: Text(result)));
                  }
                  break;

                default:
                  debugPrint("⚠️ Chưa cấu hình cho: $label");
              }
            },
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
}
