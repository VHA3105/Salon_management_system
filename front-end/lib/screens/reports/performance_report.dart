import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class PerformanceReportScreen extends StatefulWidget {
  const PerformanceReportScreen({Key? key}) : super(key: key);

  @override
  State<PerformanceReportScreen> createState() =>
      _PerformanceReportScreenState();
}

class _PerformanceReportScreenState extends State<PerformanceReportScreen> {
  String _selectedPeriod = 'Tháng 10/2025';
  bool _showComparison = false;

  final Map<String, dynamic> _reportData = {
    'totalRevenue': 250000000,
    'totalServices': 450,
    'totalCustomers': 180,
    'averageTicket': 555555,
    'previousPeriod': {
      'totalRevenue': 230000000,
      'totalServices': 420,
      'totalCustomers': 170,
      'averageTicket': 540000,
    },
    'topServices': [
      {
        'name': 'Haircut & Styling',
        'count': 120,
        'revenue': 72000000,
        'percentage': 28.8,
      },
      {
        'name': 'Facial Treatment',
        'count': 85,
        'revenue': 68000000,
        'percentage': 27.2,
      },
      {
        'name': 'Massage Therapy',
        'count': 95,
        'revenue': 57000000,
        'percentage': 22.8,
      },
      {
        'name': 'Nail Care',
        'count': 150,
        'revenue': 53000000,
        'percentage': 21.2,
      },
    ],
    'topTechnicians': [
      {
        'name': 'Nguyễn Văn A',
        'services': 65,
        'revenue': 45000000,
        'rating': 4.8,
        'avatar': AppConstants.defaultAvatar,
      },
      {
        'name': 'Trần Thị B',
        'services': 58,
        'revenue': 42000000,
        'rating': 4.9,
        'avatar': AppConstants.defaultAvatar,
      },
      {
        'name': 'Lê Văn C',
        'services': 52,
        'revenue': 38000000,
        'rating': 4.7,
        'avatar': AppConstants.defaultAvatar,
      },
    ],
  };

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
          'Báo cáo Hiệu suất',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download, color: AppTheme.primaryColor),
            onPressed: () {
              // Export report
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            GestureDetector(
              onTap: () {
                // Show period picker
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      _selectedPeriod,
                      style: AppTheme.headlineSmall.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_drop_down,
                        color: AppTheme.primaryColor),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Key Metrics
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chỉ số chính',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricItem(
                          label: 'Doanh thu',
                          value:
                              '${(_reportData['totalRevenue'] / 1000000).toStringAsFixed(0)}M',
                          icon: Icons.attach_money,
                          color: AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricItem(
                          label: 'Dịch vụ',
                          value: '${_reportData['totalServices']}',
                          icon: Icons.spa,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricItem(
                          label: 'Khách hàng',
                          value: '${_reportData['totalCustomers']}',
                          icon: Icons.people,
                          color: AppTheme.infoColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricItem(
                          label: 'TB/Khách',
                          value:
                              '${(_reportData['averageTicket'] / 1000).toStringAsFixed(0)}K',
                          icon: Icons.receipt,
                          color: AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Trend & Comparison
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Xu hướng & So sánh',
                          style: AppTheme.headlineSmall),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showComparison = !_showComparison),
                        child: Icon(
                          _showComparison
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Biểu đồ doanh thu theo ngày (placeholder)\n(Sẵn sàng tích hợp fl_chart)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                  if (_showComparison) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    _buildComparisonRow(
                      'Doanh thu',
                      _reportData['totalRevenue'] as int,
                      _reportData['previousPeriod']['totalRevenue'] as int,
                      AppTheme.successColor,
                    ),
                    const SizedBox(height: 8),
                    _buildComparisonRow(
                      'Dịch vụ',
                      _reportData['totalServices'] as int,
                      _reportData['previousPeriod']['totalServices'] as int,
                      AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    _buildComparisonRow(
                      'Khách hàng',
                      _reportData['totalCustomers'] as int,
                      _reportData['previousPeriod']['totalCustomers'] as int,
                      AppTheme.infoColor,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Top Services
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Dịch vụ hàng đầu',
                        style: AppTheme.headlineSmall,
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.star, color: Colors.amber),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['topServices'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final service = _reportData['topServices'][index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: AppTheme.primaryLight,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${index + 1}',
                                            style: const TextStyle(
                                              color: AppTheme.primaryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              service['name'],
                                              style:
                                                  AppTheme.bodyLarge.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '${service['count']} lượt',
                                              style:
                                                  AppTheme.bodySmall.copyWith(
                                                color: AppTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${(service['revenue'] / 1000000).toStringAsFixed(0)}M',
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.successColor,
                                      ),
                                    ),
                                    Text(
                                      '${service['percentage'].toStringAsFixed(1)}%',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: service['percentage'] / 100,
                              backgroundColor: Colors.grey[200],
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryColor,
                              ),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Top Technicians
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'KTV xuất sắc',
                        style: AppTheme.headlineSmall,
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.emoji_events, color: Colors.amber),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['topTechnicians'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final tech = _reportData['topTechnicians'][index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: index == 0
                                    ? Colors.amber
                                    : index == 1
                                        ? Colors.grey[400]
                                        : Colors.brown[300],
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: NetworkImage(tech['avatar']),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tech['name'],
                                    style: AppTheme.bodyLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.spa,
                                          size: 14,
                                          color: AppTheme.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${tech['services']} dịch vụ',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(Icons.star,
                                          size: 14, color: Colors.amber),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${tech['rating']}',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.textSecondary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${(tech['revenue'] / 1000000).toStringAsFixed(0)}M',
                                  style: AppTheme.bodyLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.successColor,
                                  ),
                                ),
                                Text(
                                  'Doanh thu',
                                  style: AppTheme.bodySmall.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(
    String label,
    int currentValue,
    int previousValue,
    Color color,
  ) {
    final change = currentValue - previousValue;
    final percentChange =
        previousValue != 0 ? (change / previousValue * 100) : 0.0;
    final isPositive = change >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currentValue > 1000000
                      ? '${(currentValue / 1000000).toStringAsFixed(1)}M'
                      : '$currentValue',
                  style:
                      AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  "Trước: ${previousValue > 1000000 ? (previousValue / 1000000).toStringAsFixed(1) + 'M' : previousValue}",
                  style: AppTheme.bodySmall.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: (currentValue / (currentValue + previousValue).toDouble())
              .clamp(0, 1),
          minHeight: 6,
          backgroundColor: color.withOpacity(0.15),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              isPositive ? Icons.arrow_upward : Icons.arrow_downward,
              color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
              size: 14,
            ),
            const SizedBox(width: 6),
            Text(
              '${isPositive ? '+' : ''}${percentChange.toStringAsFixed(1)}%',
              style: TextStyle(
                color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
