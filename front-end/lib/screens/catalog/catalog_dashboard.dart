import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/utils/app_theme.dart';

class CatalogDashboardScreen extends StatelessWidget {
  const CatalogDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        'label': 'Dịch vụ',
        'icon': Icons.design_services,
        'route': '/service-list'
      },
      {'label': 'Giá', 'icon': Icons.price_change, 'route': '/price-list'},
      {
        'label': 'Buffer Time',
        'icon': Icons.timer,
        'route': '/buffer-time-list'
      },
      {'label': 'Phòng', 'icon': Icons.meeting_room, 'route': '/room-list'},
      {'label': 'Thiết bị', 'icon': Icons.devices, 'route': '/equipment-list'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Cấu hình Danh mục')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: items.map((item) {
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, item['route'] as String),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item['icon'] as IconData,
                        size: 48, color: AppTheme.primaryColor),
                    const SizedBox(height: 12),
                    Text(item['label'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
