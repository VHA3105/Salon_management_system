import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class FinancialReportScreen extends StatefulWidget {
  const FinancialReportScreen({Key? key}) : super(key: key);

  @override
  State<FinancialReportScreen> createState() => _FinancialReportScreenState();
}

class _FinancialReportScreenState extends State<FinancialReportScreen> {
  String _selectedPeriod = 'Tháng 10/2025';
  bool _showComparison = false;

  final Map<String, dynamic> _reportData = {
    'revenue': {
      'services': 180000000,
      'products': 45000000,
      'other': 5000000,
      'total': 230000000,
    },
    'expenses': {
      'salary': 125000000,
      'inventory': 25000000,
      'rent': 15000000,
      'utilities': 8000000,
      'marketing': 5000000,
      'other': 7000000,
      'total': 185000000,
    },
    'profit': 45000000,
    'profitMargin': 19.6,
    'previousMonth': {
      'revenue': 210000000,
      'expenses': 165000000,
      'profit': 45000000,
    }
  };

  late final Map<String, double> _expensePercentages;

  @override
  void initState() {
    super.initState();
    _calculateExpensePercentages();
  }

  void _calculateExpensePercentages() {
    final totalExpenses = (_reportData['expenses']['total'] as int).toDouble();
    _expensePercentages = {
      'Lương nhân viên':
          ((_reportData['expenses']['salary'] as int).toDouble() /
              totalExpenses *
              100),
      'Nhập hàng': ((_reportData['expenses']['inventory'] as int).toDouble() /
          totalExpenses *
          100),
      'Thuê mặt bằng': ((_reportData['expenses']['rent'] as int).toDouble() /
          totalExpenses *
          100),
      'Điện nước': ((_reportData['expenses']['utilities'] as int).toDouble() /
          totalExpenses *
          100),
      'Marketing': ((_reportData['expenses']['marketing'] as int).toDouble() /
          totalExpenses *
          100),
      'Khác': ((_reportData['expenses']['other'] as int).toDouble() /
          totalExpenses *
          100),
    };
  }

  String _formatPercentage(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  String _formatRatio(double value) {
    return '${value.toStringAsFixed(2)}x';
  }

  @override
  Widget build(BuildContext context) {
    final profit = _reportData['profit'] as int;
    final isProfitable = profit > 0;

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
          'Báo cáo Tài chính',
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

            // Profit/Loss Summary
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kết quả kinh doanh',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isProfitable
                            ? [AppTheme.successColor, const Color(0xFF2E7D32)]
                            : [AppTheme.errorColor, const Color(0xFFC62828)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isProfitable
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              isProfitable ? 'LỢI NHUẬN' : 'LỖ',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${profit.abs().toStringAsFixed(0)}đ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Tỷ suất: ${_reportData['profitMargin'].toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Key Financial Metrics
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Chỉ số tài chính chính',
                      style: AppTheme.headlineSmall),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _buildMetricCard(
                        'Tỷ suất lợi nhuận',
                        '${_reportData['profitMargin'].toStringAsFixed(1)}%',
                        AppTheme.successColor,
                        Icons.trending_up,
                      ),
                      _buildMetricCard(
                        'Tỷ lệ chi phí',
                        _formatPercentage(
                            (_reportData['expenses']['total'] as int) /
                                (_reportData['revenue']['total'] as int) *
                                100),
                        AppTheme.errorColor,
                        Icons.trending_down,
                      ),
                      _buildMetricCard(
                        'Doanh thu/Chi phí',
                        _formatRatio((_reportData['revenue']['total'] as int) /
                            (_reportData['expenses']['total'] as int)),
                        AppTheme.infoColor,
                        Icons.bar_chart,
                      ),
                      _buildMetricCard(
                        'Chi phí lương / DT',
                        _formatPercentage(
                            (_reportData['expenses']['salary'] as int) /
                                (_reportData['revenue']['total'] as int) *
                                100),
                        Colors.orange,
                        Icons.person,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Month Comparison
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('So sánh tháng trước',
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
                  const SizedBox(height: 16),
                  const Divider(),
                  if (_showComparison) ...[
                    const SizedBox(height: 16),
                    _buildComparisonRow(
                      'Doanh thu',
                      _reportData['revenue']['total'] as int,
                      _reportData['previousMonth']['revenue'] as int,
                      AppTheme.successColor,
                    ),
                    const SizedBox(height: 12),
                    _buildComparisonRow(
                      'Chi phí',
                      _reportData['expenses']['total'] as int,
                      _reportData['previousMonth']['expenses'] as int,
                      AppTheme.errorColor,
                    ),
                    const SizedBox(height: 12),
                    _buildComparisonRow(
                      'Lợi nhuận',
                      _reportData['profit'] as int,
                      _reportData['previousMonth']['profit'] as int,
                      AppTheme.successColor,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chart Placeholder
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Biểu đồ doanh thu & chi phí',
                      style: AppTheme.headlineSmall),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Biểu đồ cột so sánh doanh thu & chi phí\n(Sẵn sàng tích hợp charts_flutter)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Expense Breakdown with Percentages
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.pie_chart,
                          color: AppTheme.errorColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text('Chi phí chi tiết (%)',
                          style: AppTheme.headlineSmall),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildExpenseRowWithPercentage(
                    'Lương nhân viên',
                    _reportData['expenses']['salary'].toDouble(),
                    _expensePercentages['Lương nhân viên'] ?? 0,
                    AppTheme.errorColor,
                  ),
                  _buildExpenseRowWithPercentage(
                    'Nhập hàng',
                    _reportData['expenses']['inventory'].toDouble(),
                    _expensePercentages['Nhập hàng'] ?? 0,
                    AppTheme.errorColor,
                  ),
                  _buildExpenseRowWithPercentage(
                    'Thuê mặt bằng',
                    _reportData['expenses']['rent'].toDouble(),
                    _expensePercentages['Thuê mặt bằng'] ?? 0,
                    AppTheme.errorColor,
                  ),
                  _buildExpenseRowWithPercentage(
                    'Điện nước',
                    _reportData['expenses']['utilities'].toDouble(),
                    _expensePercentages['Điện nước'] ?? 0,
                    AppTheme.errorColor,
                  ),
                  _buildExpenseRowWithPercentage(
                    'Marketing',
                    _reportData['expenses']['marketing'].toDouble(),
                    _expensePercentages['Marketing'] ?? 0,
                    AppTheme.errorColor,
                  ),
                  _buildExpenseRowWithPercentage(
                    'Khác',
                    _reportData['expenses']['other'].toDouble(),
                    _expensePercentages['Khác'] ?? 0,
                    AppTheme.errorColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_downward,
                          color: AppTheme.successColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Doanh thu',
                        style: AppTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildFinancialRow(
                    'Dịch vụ',
                    _reportData['revenue']['services'].toDouble(),
                    AppTheme.successColor,
                  ),
                  _buildFinancialRow(
                    'Bán hàng',
                    _reportData['revenue']['products'].toDouble(),
                    AppTheme.successColor,
                  ),
                  _buildFinancialRow(
                    'Khác',
                    _reportData['revenue']['other'].toDouble(),
                    AppTheme.successColor,
                  ),
                  const SizedBox(height: 8),
                  const Divider(thickness: 2),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tổng doanh thu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_reportData['revenue']['total'].toStringAsFixed(0)}đ',
                        style: const TextStyle(
                          color: AppTheme.successColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Expense Breakdown
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.arrow_upward,
                          color: AppTheme.errorColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Chi phí',
                        style: AppTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildFinancialRow(
                    'Lương nhân viên',
                    _reportData['expenses']['salary'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  _buildFinancialRow(
                    'Nhập hàng',
                    _reportData['expenses']['inventory'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  _buildFinancialRow(
                    'Thuê mặt bằng',
                    _reportData['expenses']['rent'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  _buildFinancialRow(
                    'Điện nước',
                    _reportData['expenses']['utilities'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  _buildFinancialRow(
                    'Marketing',
                    _reportData['expenses']['marketing'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  _buildFinancialRow(
                    'Khác',
                    _reportData['expenses']['other'].toDouble(),
                    AppTheme.errorColor,
                  ),
                  const SizedBox(height: 8),
                  const Divider(thickness: 2),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tổng chi phí',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_reportData['expenses']['total'].toStringAsFixed(0)}đ',
                        style: const TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cash Flow Summary
            CustomCard(
              color: AppTheme.infoColor.withOpacity(0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.account_balance_wallet,
                          color: AppTheme.infoColor),
                      SizedBox(width: 12),
                      Text(
                        'Dòng tiền',
                        style: AppTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.add_circle,
                                  color: AppTheme.successColor, size: 28),
                              const SizedBox(height: 8),
                              const Text(
                                'Thu vào',
                                style: TextStyle(
                                  color: AppTheme.successColor,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(_reportData['revenue']['total'] / 1000000).toStringAsFixed(0)}M',
                                style: const TextStyle(
                                  color: AppTheme.successColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.remove_circle,
                                  color: AppTheme.errorColor, size: 28),
                              const SizedBox(height: 8),
                              const Text(
                                'Chi ra',
                                style: TextStyle(
                                  color: AppTheme.errorColor,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(_reportData['expenses']['total'] / 1000000).toStringAsFixed(0)}M',
                                style: const TextStyle(
                                  color: AppTheme.errorColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

  Widget _buildFinancialRow(String label, double amount, Color color) {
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
                  color: color.withOpacity(0.5),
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
            '${amount.toStringAsFixed(0)}đ',
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
    String label,
    int currentValue,
    int previousValue,
    Color color,
  ) {
    final change = currentValue - previousValue;
    final percentChange = (change / previousValue * 100);
    final isPositive = change >= 0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(currentValue / 1000000).toStringAsFixed(1)}M',
                  style:
                      AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Tháng trước: ${(previousValue / 1000000).toStringAsFixed(1)}M',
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
          backgroundColor: color.withOpacity(0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              isPositive ? Icons.arrow_upward : Icons.arrow_downward,
              color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
              size: 16,
            ),
            const SizedBox(width: 4),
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

  Widget _buildExpenseRowWithPercentage(
    String label,
    double amount,
    double percentage,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(label, style: AppTheme.bodyMedium),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${amount.toStringAsFixed(0)}đ',
                    style: AppTheme.bodyMedium
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: AppTheme.bodySmall.copyWith(color: color),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 6,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }
}
