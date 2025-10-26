import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';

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
            CustomCard(
              color: AppTheme.primaryColor,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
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
                  const Icon(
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
                    'Khách hàng',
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
              crossAxisCount: 4,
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
                  'Giá',
                  Icons.price_change,
                  Colors.teal,
                ),
                _buildQuickActionButton(
                  context,
                  'Buffer Time',
                  Icons.timer,
                  Colors.orange,
                ),
                _buildQuickActionButton(
                  context,
                  'Phòng',
                  Icons.meeting_room,
                  Colors.blueGrey,
                ),
                _buildQuickActionButton(
                  context,
                  'Thiết bị',
                  Icons.devices,
                  Colors.indigo,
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
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 28),
            onPressed: () {
              debugPrint("➡️ Đã nhấn: $label");

              switch (label) {
                case 'Buffer Time':
                  Navigator.pushNamed(context, '/catalog-buffer-time-list');
                  break;

                case 'Giá':
                  Navigator.pushNamed(context, '/price-list');
                  break;

                case 'Dịch vụ':
                  Navigator.pushNamed(context, '/catalog-service-list');
                  break;

                case 'Thiết bị':
                  Navigator.pushNamed(context, '/catalog-equipment-list');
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
                  Navigator.pushNamed(context, '/payment-list');
                  break;

                case 'Báo cáo':
                  Navigator.pushNamed(context, '/report-list');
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
