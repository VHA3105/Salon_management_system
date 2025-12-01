import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _openQuick(BuildContext context, String label) {
    switch (label) {
      case 'Dịch vụ':
        Navigator.pushNamed(context, '/services');
        break;
      case 'Resource':
        Navigator.pushNamed(context, '/resources');
        break;
      case 'Khách hàng': // thêm
        Navigator.pushNamed(context, '/customers');
        break;
      case 'Users':
        Navigator.pushNamed(context, '/users');
        break;
      case 'Products':
        Navigator.pushNamed(context, '/products');
        break;
      case 'Ca làm việc':
        Navigator.pushNamed(context, '/shifts');
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chưa cấu hình: $label')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _openQuick(context, value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Dịch vụ', child: Text('Quản lý Dịch vụ')),
              PopupMenuItem(value: 'Resource', child: Text('Quản lý Resource')),
              PopupMenuItem(
                  value: 'Khách hàng',
                  child: Text('Quản lý Khách hàng')), // thêm
              PopupMenuItem(value: 'Users', child: Text('Quản lý Users')),
              PopupMenuItem(value: 'Products', child: Text('Quản lý Sản phẩm')),
              PopupMenuItem(
                  value: 'Ca làm việc', child: Text('Quản lý Ca làm việc')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thống kê nhanh (placeholder)
            Row(
              children: [
                Expanded(
                    child: _statCard('Lịch hẹn', '12', Icons.calendar_today,
                        AppTheme.primaryColor)),
                const SizedBox(width: 12),
                Expanded(
                    child: _statCard('Khách hàng', '45', Icons.people,
                        AppTheme.successColor)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _statCard('Doanh thu', '15.5M', Icons.attach_money,
                        AppTheme.warningColor)),
                const SizedBox(width: 12),
                Expanded(
                    child: _statCard('Hoàn thành', '8', Icons.check_circle,
                        AppTheme.infoColor)),
              ],
            ),
            const SizedBox(height: 24),

            const Text('Truy cập nhanh', style: AppTheme.headlineSmall),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              children: [
                _quickButton(
                    context, 'Dịch vụ', Icons.design_services, Colors.purple),
                _quickButton(
                    context, 'Resource', Icons.meeting_room, Colors.blueGrey),
                _quickButton(context, 'Khách hàng', Icons.people, Colors.green),
                _quickButton(
                    context, 'Users', Icons.person, Colors.orange), // thêm
                _quickButton(
                    context, 'Products', Icons.inventory_2, Colors.teal),
                _quickButton(context, 'Ca làm việc', Icons.access_time,
                    Colors.deepPurple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: color, size: 28),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.trending_up, color: color, size: 16),
            ),
          ]),
          const SizedBox(height: 12),
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _quickButton(
      BuildContext context, String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15)),
          child: IconButton(
              icon: Icon(icon, color: color, size: 28),
              onPressed: () => _openQuick(context, label)),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center),
      ],
    );
  }
}
