import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class SalaryReportScreen extends StatefulWidget {
  const SalaryReportScreen({Key? key}) : super(key: key);

  @override
  State<SalaryReportScreen> createState() => _SalaryReportScreenState();
}

class _SalaryReportScreenState extends State<SalaryReportScreen> {
  String _selectedPeriod = 'Tháng 10/2025';
  bool _showComparison = false;

  final Map<String, dynamic> _reportData = {
    'totalEmployees': 15,
    'totalSalary': 125000000,
    'totalCommission': 18500000,
    'totalBonus': 5000000,
    'totalDeduction': 1200000,
    'totalPaid': 147300000,
    'previousPeriod': {
      'totalSalary': 120000000,
      'totalCommission': 16000000,
      'totalBonus': 6000000,
      'totalPaid': 142000000,
      'totalEmployees': 14,
    },
    'departments': [
      {
        'name': 'Kỹ thuật viên',
        'employees': 8,
        'totalSalary': 85000000,
      },
      {
        'name': 'Quản lý',
        'employees': 3,
        'totalSalary': 45000000,
      },
      {
        'name': 'Lễ tân',
        'employees': 4,
        'totalSalary': 17300000,
      },
    ],
    'topEarners': [
      {
        'name': 'Trần Thị B',
        'role': 'Quản lý',
        'salary': 16000000,
        'avatar': AppConstants.defaultAvatar,
      },
      {
        'name': 'Nguyễn Văn A',
        'role': 'Kỹ thuật viên',
        'salary': 10800000,
        'avatar': AppConstants.defaultAvatar,
      },
      {
        'name': 'Lê Văn C',
        'role': 'Kỹ thuật viên',
        'salary': 8300000,
        'avatar': AppConstants.defaultAvatar,
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final avgSalary = (_reportData['totalSalary'] as int) /
        (_reportData['totalEmployees'] as int);
    final payrollRatio = (_reportData['totalPaid'] as int) /
        ((_reportData['totalSalary'] as int) +
            (_reportData['totalCommission'] as int));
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
          'Báo cáo Lương',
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

            // Summary Card
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tổng quan',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Total paid
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryColor, Color(0xFF8E24AA)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Tổng chi trả lương',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_reportData['totalPaid'].toStringAsFixed(0)}đ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Breakdown
                  _buildBreakdownRow(
                    'Lương cơ bản',
                    _reportData['totalSalary'].toDouble(),
                    AppTheme.infoColor,
                  ),
                  _buildBreakdownRow(
                    'Hoa hồng',
                    _reportData['totalCommission'].toDouble(),
                    AppTheme.successColor,
                  ),
                  _buildBreakdownRow(
                    'Thưởng',
                    _reportData['totalBonus'].toDouble(),
                    AppTheme.successColor,
                  ),
                  _buildBreakdownRow(
                    'Khấu trừ',
                    -_reportData['totalDeduction'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  const SizedBox(height: 12),

                  // Employee count
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people, color: AppTheme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Tổng ${_reportData['totalEmployees']} nhân viên',
                          style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Key Metrics
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chỉ số chính', style: AppTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'Tổng chi trả',
                          _formatCurrency(_reportData['totalPaid'] as int),
                          AppTheme.primaryColor,
                          Icons.payments,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          'Lương TB',
                          _formatCurrency(avgSalary.round()),
                          AppTheme.infoColor,
                          Icons.person,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'Hoa hồng',
                          _formatCurrency(
                              _reportData['totalCommission'] as int),
                          AppTheme.successColor,
                          Icons.monetization_on,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          'Tỷ lệ chi trả',
                          '${(payrollRatio).toStringAsFixed(2)}x',
                          Colors.orange,
                          Icons.assessment,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Comparison with previous period
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('So sánh kỳ trước',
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
                  if (_showComparison) ...[
                    const SizedBox(height: 12),
                    _buildComparisonRow(
                      'Tổng chi trả',
                      _reportData['totalPaid'] as int,
                      _reportData['previousPeriod']['totalPaid'] as int,
                      AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    _buildComparisonRow(
                      'Tổng lương',
                      _reportData['totalSalary'] as int,
                      _reportData['previousPeriod']['totalSalary'] as int,
                      AppTheme.infoColor,
                    ),
                    const SizedBox(height: 8),
                    _buildComparisonRow(
                      'Nhân viên',
                      _reportData['totalEmployees'] as int,
                      _reportData['previousPeriod']['totalEmployees'] as int,
                      AppTheme.primaryColor,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chart placeholder
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Biểu đồ chi lương',
                      style: AppTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Biểu đồ phân bổ lương (placeholder)\n(Sẵn sàng tích hợp fl_chart)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // By Department
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theo bộ phận',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['departments'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final dept = _reportData['departments'][index];
                      final percentage =
                          (dept['totalSalary'] / _reportData['totalPaid'] * 100)
                              .toStringAsFixed(1);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.group,
                                        color: AppTheme.primaryColor,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          dept['name'],
                                          style: AppTheme.bodyLarge.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${dept['employees']} nhân viên',
                                          style: AppTheme.bodySmall.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${dept['totalSalary'].toStringAsFixed(0)}đ',
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    Text(
                                      '$percentage%',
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
                              value: double.parse(percentage) / 100,
                              backgroundColor: AppTheme.primaryLight,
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

            // Top Earners
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'Top thu nhập',
                        style: AppTheme.headlineSmall,
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.trending_up, color: AppTheme.successColor),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['topEarners'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final employee = _reportData['topEarners'][index];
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
                              radius: 20,
                              backgroundImage: NetworkImage(employee['avatar']),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    employee['name'],
                                    style: AppTheme.bodyLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    employee['role'],
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${employee['salary'].toStringAsFixed(0)}đ',
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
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

  Widget _buildBreakdownRow(String label, double amount, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
          Text(
            '${amount >= 0 ? '' : '-'}${amount.abs().toStringAsFixed(0)}đ',
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(
      String label, int currentValue, int previousValue, Color color) {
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
                  'Trước: ${previousValue > 1000000 ? (previousValue / 1000000).toStringAsFixed(1) + 'M' : previousValue}',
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

  String _formatCurrency(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    return value.toString();
  }
}
