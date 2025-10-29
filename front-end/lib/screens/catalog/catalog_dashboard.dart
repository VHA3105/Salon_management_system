import 'package:flutter/material.dart';
import 'package:management/screens/catalog/providers/service_provider.dart';
import 'package:provider/provider.dart';
import 'package:management/utils/app_navigator.dart';
import 'package:management/utils/app_theme.dart';

class CatalogDashboard extends StatelessWidget {
  const CatalogDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Preload ServiceProvider (nếu cần khởi tạo dữ liệu)
    Provider.of<ServiceProvider>(context, listen: false);

    final catalogItems = [
      {
        'title': 'Phòng',
        'icon': Icons.meeting_room_outlined,
        'description': 'Quản lý danh sách các phòng dịch vụ.',
        'onTap': () => AppNavigator.toCatalogRoomList(context),
      },
      {
        'title': 'Thiết bị',
        'icon': Icons.build_circle_outlined,
        'description': 'Quản lý danh sách thiết bị sử dụng trong dịch vụ.',
        'onTap': () => AppNavigator.toCatalogEquipmentList(context),
      },
      {
        'title': 'Bảng giá',
        'icon': Icons.price_change_outlined,
        'description': 'Quản lý danh mục bảng giá dịch vụ và sản phẩm.',
        'onTap': () => AppNavigator.toPriceList(context),
      },
      {
        'title': 'Phòng',
        'icon': Icons.meeting_room_outlined,
        'description': 'Quản lý các phòng phục vụ khách hàng.',
      },
      {
        'title': 'Bảng giá',
        'icon': Icons.price_change_outlined,
        'description': 'Quản lý danh mục bảng giá dịch vụ và sản phẩm.',
        'onTap': () => AppNavigator.toPriceList(context),
      },
      {
        'title': 'Buffer Time',
        'icon': Icons.timer_outlined,
        'description': 'Cấu hình thời gian chờ giữa các dịch vụ.',
        'onTap': () => AppNavigator.toCatalogBufferTimeList(context),
      },
      {
        'title': 'Dịch vụ',
        'icon': Icons.room_service,
        'description': 'Quản lý danh mục các dịch vụ spa, làm đẹp, chăm sóc.',
        'onTap': () => AppNavigator.toCatalogServiceList(context),
      },
      {
        'title': 'Sản phẩm',
        'icon': Icons.inventory_2,
        'description': 'Danh mục sản phẩm bán và sử dụng trong điều trị.',
        'onTap': () => _showComingSoon(context),
      },
      {
        'title': 'Gói liệu trình',
        'icon': Icons.medical_services_outlined,
        'description': 'Tạo và quản lý các gói điều trị, combo dịch vụ.',
        'onTap': () => _showComingSoon(context),
      },
      {
        'title': 'Nhà cung cấp',
        'icon': Icons.store_mall_directory_outlined,
        'description':
            'Quản lý thông tin và lịch sử giao dịch với nhà cung cấp.',
        'onTap': () => _showComingSoon(context),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục Cấu hình'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: catalogItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final item = catalogItems[index];
            return _CatalogCard(
              title: item['title'] as String,
              icon: item['icon'] as IconData,
              description: item['description'] as String,
              onTap: item['onTap'] as VoidCallback,
            );
          },
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tính năng đang phát triển')),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _CatalogCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: Colors.grey.withOpacity(0.15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryLight.withOpacity(0.4),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: AppTheme.primaryDark),
              const SizedBox(height: 12),
              Text(
                title,
                style: AppTheme.headlineSmall
                    .copyWith(color: AppTheme.primaryDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style:
                    AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
