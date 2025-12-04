import 'package:flutter/material.dart';
import '../../widgets/custom_card.dart';
import '../../utils/app_theme.dart';

class AppointmentsReportScreen extends StatefulWidget {
  const AppointmentsReportScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsReportScreen> createState() =>
      _AppointmentsReportScreenState();
}

class _AppointmentsReportScreenState extends State<AppointmentsReportScreen> {
  final Map<String, dynamic> _reportData = {
    'total': 1200,
    'completed': 980,
    'noShow': 40,
    'cancelled': 60,
    'revenue': 230000000, // VND
    'avgPerAppointment': 191666,
    'topServices': [
      {'name': 'Haircut', 'count': 320, 'revenue': 72000000},
      {'name': 'Facial', 'count': 210, 'revenue': 56000000},
      {'name': 'Massage', 'count': 150, 'revenue': 36000000},
    ],
    'topStaff': [
      {'name': 'Nguyễn Văn A', 'count': 180},
      {'name': 'Trần Thị B', 'count': 160},
      {'name': 'Lê Văn C', 'count': 145},
    ],
    'dailyCounts': List.generate(30, (i) => 20 + (i % 7) * 10),
    'previousPeriod': {
      'total': 1100,
      'completed': 900,
      'noShow': 50,
      'cancelled': 60,
      'revenue': 210000000,
    }
  };

  bool _showComparison = false;

  @override
  Widget build(BuildContext context) {
    final prev = _reportData['previousPeriod'] as Map<String, dynamic>;
    final total = _reportData['total'] as int;
    final completed = _reportData['completed'] as int;
    final noShow = _reportData['noShow'] as int;
    final cancelled = _reportData['cancelled'] as int;
    final revenue = _reportData['revenue'] as int;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Báo cáo Lịch hẹn',
            style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppTheme.primaryColor),
            onPressed: () {
              // Export appointments report
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPI row
          Row(
            children: [
              Expanded(
                  child: _buildMetricCard('Tổng lượt', _formatNumber(total),
                      Colors.pink, Icons.event_available)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildMetricCard(
                      'Hoàn thành',
                      _formatNumber(completed),
                      Colors.green,
                      Icons.check_circle)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildMetricCard('Huỷ + No-show',
                      '${noShow + cancelled}', Colors.red, Icons.cancel)),
            ],
          ),
          const SizedBox(height: 16),

          // Revenue and average
          Row(
            children: [
              Expanded(
                  child: _buildMetricCard('Doanh thu', _formatCurrency(revenue),
                      Colors.deepPurple, Icons.attach_money)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildMetricCard(
                      'TB/ lượt',
                      _formatCurrency(_reportData['avgPerAppointment'] as int),
                      Colors.orange,
                      Icons.show_chart)),
            ],
          ),
          const SizedBox(height: 16),

          // Comparison toggle
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('So sánh kỳ trước',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Switch(
                      value: _showComparison,
                      onChanged: (v) => setState(() => _showComparison = v),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                if (_showComparison) ...[
                  _buildComparisonRow(
                      'Tổng lượt', total, prev['total'] as int, Colors.pink),
                  const SizedBox(height: 8),
                  _buildComparisonRow('Hoàn thành', completed,
                      prev['completed'] as int, Colors.green),
                  const SizedBox(height: 8),
                  _buildComparisonRow(
                      'Huỷ', cancelled, prev['cancelled'] as int, Colors.red),
                ] else ...[
                  const Text('Bật so sánh để xem thay đổi theo kỳ trước',
                      style: TextStyle(color: Colors.grey)),
                ]
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Chart placeholder
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Xu hướng theo ngày',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.primaryLight,
                  ),
                  child: Center(
                      child: Text(
                          'Biểu đồ lượt đặt (thay bằng fl_chart khi tích hợp)',
                          style: TextStyle(color: Colors.grey[700]))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Top services
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dịch vụ phổ biến',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...(_reportData['topServices'] as List<dynamic>).map((s) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s['name']),
                    subtitle: Text(
                        'Lượt: ${s['count']} - Doanh thu: ${_formatCurrency(s['revenue'] as int)}'),
                    trailing: Text(
                        '${((s['count'] as int) / total * 100).toStringAsFixed(1)}%'),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Top staff
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nhân viên hoạt động nhiều',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...(_reportData['topStaff'] as List<dynamic>).map((s) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s['name']),
                    trailing: Text('Lượt: ${s['count']}'),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // No-shows and cancellations details
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chi tiết Huỷ / Vắng',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_off, color: Colors.red),
                  title: const Text('Vắng không báo trước'),
                  trailing: Text('$noShow'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.remove_circle_outline,
                      color: Colors.orange),
                  title: const Text('Khách huỷ'),
                  trailing: Text('$cancelled'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(label,
                  style:
                      AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(
      String label, int currentValue, int previousValue, Color color) {
    final change = currentValue - previousValue;
    final percent = previousValue != 0 ? (change / previousValue * 100) : 0.0;
    final isPositive = change >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium),
            Text('$currentValue',
                style:
                    AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (currentValue / (currentValue + previousValue).toDouble())
              .clamp(0, 1),
          backgroundColor: color.withOpacity(0.12),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${isPositive ? '+' : ''}${percent.toStringAsFixed(1)}% so với kỳ trước',
            style: TextStyle(
                color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  String _formatCurrency(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M đ';
    return '$value đ';
  }

  String _formatNumber(int value) {
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
    return value.toString();
  }
}
