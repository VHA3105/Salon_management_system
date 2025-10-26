/*aimport 'package:flutter/material.dart';
import 'package:management/utils/app_theme.dart';
import 'package:management/widgets/custom_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {
              // TODO: Xử lý thông báo
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              // TODO: Xử lý tìm kiếm
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chào buổi sáng! 👋',
                    style: AppTheme.headlineSmall.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hôm nay bạn có 5 lịch hẹn',
                    style: AppTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Stats
            const Text(
              'Thống kê nhanh',
              style: AppTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard(
                  'Lịch hẹn hôm nay',
                  '12',
                  Icons.calendar_today,
                  AppTheme.primaryColor,
                ),
                _buildStatCard(
                  'Khách hàng mới',
                  '5',
                  Icons.person_add,
                  AppTheme.successColor,
                ),
                _buildStatCard(
                  'Doanh thu',
                  '8.5tr',
                  Icons.attach_money,
                  AppTheme.infoColor,
                ),
                _buildStatCard(
                  'Tồn kho cảnh báo',
                  '3',
                  Icons.warning,
                  AppTheme.warningColor,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Thao tác nhanh',
              style: AppTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildActionCard(
                  'Đặt lịch mới',
                  Icons.add_circle_outline,
                  AppTheme.primaryColor,
                  () {
                    Navigator.pushNamed(context, '/appointment');
                  },
                ),
                _buildActionCard(
                  'Quản lý khách hàng',
                  Icons.people_outline,
                  AppTheme.successColor,
                  () {
                    Navigator.pushNamed(context, '/customers');
                  },
                ),
                _buildActionCard(
                  'Kiểm kho',
                  Icons.inventory_2_outlined,
                  AppTheme.infoColor,
                  () {
                    Navigator.pushNamed(context, '/inventory');
                  },
                ),
                _buildActionCard(
                  'Báo cáo',
                  Icons.analytics_outlined,
                  AppTheme.warningColor,
                  () {
                    Navigator.pushNamed(context, '/financial-report');
                  },
                ),
                // ✅ Nút mới: Danh mục cấu hình (Catalog)
                _buildActionCard(
                  'Danh mục cấu hình',
                  Icons.settings_applications_outlined,
                  AppTheme.primaryDark,
                  () {
                    Navigator.pushNamed(context, '/catalog-dashboard');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---- Helper widgets ----
  static Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return CustomCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Widget _buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return CustomCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
*/
