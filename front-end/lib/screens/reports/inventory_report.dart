import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class InventoryReportScreen extends StatefulWidget {
  const InventoryReportScreen({Key? key}) : super(key: key);

  @override
  State<InventoryReportScreen> createState() => _InventoryReportScreenState();
}

class _InventoryReportScreenState extends State<InventoryReportScreen> {
  String _selectedPeriod = 'Tháng 10/2025';
  bool _showAnalysis = false;

  final Map<String, dynamic> _reportData = {
    'totalValue': 85000000,
    'totalProducts': 145,
    'totalImport': 25000000,
    'totalExport': 18000000,
    'previousMonth': {
      'totalValue': 92000000,
      'totalImport': 22000000,
      'totalExport': 20000000,
    },
    'categories': [
      {
        'name': 'Dầu gội',
        'products': 35,
        'value': 28000000,
        'percentage': 32.9,
      },
      {
        'name': 'Mỹ phẩm',
        'products': 48,
        'value': 35000000,
        'percentage': 41.2,
      },
      {
        'name': 'Vật dụng',
        'products': 62,
        'value': 22000000,
        'percentage': 25.9,
      },
    ],
    'topMoving': [
      {
        'name': 'Dầu gội Kerasys',
        'sku': 'DG001',
        'imported': 200,
        'exported': 150,
        'remaining': 150,
        'unit': 'chai',
      },
      {
        'name': 'Serum Vitamin C',
        'sku': 'MP001',
        'imported': 100,
        'exported': 75,
        'remaining': 25,
        'unit': 'lọ',
      },
      {
        'name': 'Khăn trải giường',
        'sku': 'VD001',
        'imported': 150,
        'exported': 70,
        'remaining': 80,
        'unit': 'cái',
      },
    ],
    'lowStock': [
      {
        'name': 'Mặt nạ Collagen',
        'sku': 'MP002',
        'stock': 5,
        'minStock': 20,
        'unit': 'hộp',
      },
      {
        'name': 'Khăn mặt',
        'sku': 'VD002',
        'stock': 0,
        'minStock': 100,
        'unit': 'cái',
      },
    ],
  };

  late double _inventoryTurnover;
  late double _warehouseEfficiency;

  @override
  void initState() {
    super.initState();
    _calculateMetrics();
  }

  void _calculateMetrics() {
    // Inventory Turnover Ratio = totalExport / avgInventory
    final avgInventory = ((_reportData['totalValue'] as int) +
            (_reportData['previousMonth']['totalValue'] as int)) /
        2.0;
    _inventoryTurnover = (_reportData['totalExport'] as int) / avgInventory;

    // Warehouse Efficiency = (totalExport / totalImport) * 100
    _warehouseEfficiency = ((_reportData['totalExport'] as int) /
        (_reportData['totalImport'] as int) *
        100);
  }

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
          'Báo cáo Kho hàng',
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
                    'Tổng quan kho',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Total value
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
                          'Tổng giá trị kho',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${(_reportData['totalValue'] / 1000000).toStringAsFixed(1)}M',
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

                  // Stats
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          label: 'Sản phẩm',
                          value: '${_reportData['totalProducts']}',
                          icon: Icons.inventory_2,
                          color: AppTheme.infoColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatItem(
                          label: 'Nhập',
                          value:
                              '${(_reportData['totalImport'] / 1000000).toStringAsFixed(0)}M',
                          icon: Icons.arrow_downward,
                          color: AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatItem(
                          label: 'Xuất',
                          value:
                              '${(_reportData['totalExport'] / 1000000).toStringAsFixed(0)}M',
                          icon: Icons.arrow_upward,
                          color: AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Inventory Metrics
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chỉ số kho hàng',
                    style: AppTheme.headlineSmall,
                  ),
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
                        'Tỷ lệ luân chuyển',
                        '${_inventoryTurnover.toStringAsFixed(2)}x',
                        Colors.blue,
                        Icons.trending_up,
                      ),
                      _buildMetricCard(
                        'Hiệu suất kho',
                        '${_warehouseEfficiency.toStringAsFixed(1)}%',
                        Colors.green,
                        Icons.warehouse,
                      ),
                      _buildMetricCard(
                        'Tồn bình quân',
                        '${((_reportData['totalValue'] as int) / 1000000).toStringAsFixed(1)}M',
                        AppTheme.primaryColor,
                        Icons.inventory_2,
                      ),
                      _buildMetricCard(
                        'Sản phẩm nguy hiểm',
                        '${_reportData['lowStock'].length}',
                        AppTheme.errorColor,
                        Icons.warning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Movement Comparison
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Nhập/Xuất so sánh',
                        style: AppTheme.headlineSmall,
                      ),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showAnalysis = !_showAnalysis),
                        child: Icon(
                          _showAnalysis ? Icons.expand_less : Icons.expand_more,
                          color: AppTheme.primaryColor,
                        ),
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.arrow_downward,
                                  color: AppTheme.successColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                'Nhập',
                                style: AppTheme.bodySmall
                                    .copyWith(color: AppTheme.successColor),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${((_reportData['totalImport'] as int) / 1000000).toStringAsFixed(0)}M',
                                style: const TextStyle(
                                  color: AppTheme.successColor,
                                  fontSize: 18,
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.warningColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.arrow_upward,
                                  color: AppTheme.warningColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                'Xuất',
                                style: AppTheme.bodySmall
                                    .copyWith(color: AppTheme.warningColor),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${((_reportData['totalExport'] as int) / 1000000).toStringAsFixed(0)}M',
                                style: const TextStyle(
                                  color: AppTheme.warningColor,
                                  fontSize: 18,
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.infoColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.difference,
                                  color: AppTheme.infoColor, size: 24),
                              const SizedBox(height: 8),
                              Text(
                                'Chênh',
                                style: AppTheme.bodySmall
                                    .copyWith(color: AppTheme.infoColor),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(((_reportData['totalImport'] as int) - (_reportData['totalExport'] as int)) / 1000000).toStringAsFixed(0)}M',
                                style: const TextStyle(
                                  color: AppTheme.infoColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_showAnalysis) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildComparisonDetail(
                      'Giá trị kho',
                      _reportData['totalValue'] as int,
                      _reportData['previousMonth']['totalValue'] as int,
                    ),
                    const SizedBox(height: 12),
                    _buildComparisonDetail(
                      'Lượng nhập',
                      _reportData['totalImport'] as int,
                      _reportData['previousMonth']['totalImport'] as int,
                    ),
                    const SizedBox(height: 12),
                    _buildComparisonDetail(
                      'Lượng xuất',
                      _reportData['totalExport'] as int,
                      _reportData['previousMonth']['totalExport'] as int,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Movement Chart Placeholder
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Biểu đồ luân chuyển theo tuần',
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
                        'Biểu đồ đường - Nhập/Xuất theo tuần\n(Sẵn sàng tích hợp fl_chart)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theo danh mục',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['categories'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final category = _reportData['categories'][index];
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
                                        Icons.category,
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
                                          category['name'],
                                          style: AppTheme.bodyLarge.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${category['products']} sản phẩm',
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
                                      '${(category['value'] / 1000000).toStringAsFixed(0)}M',
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryColor,
                                      ),
                                    ),
                                    Text(
                                      '${category['percentage'].toStringAsFixed(1)}%',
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
                              value: category['percentage'] / 100,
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

            // Top Moving Products
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sản phẩm luân chuyển nhiều',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _reportData['topMoving'].length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final product = _reportData['topMoving'][index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                    Icons.trending_up,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product['name'],
                                        style: AppTheme.bodyLarge.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'SKU: ${product['sku']}',
                                        style: AppTheme.bodySmall.copyWith(
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildMovementItem(
                                    label: 'Nhập',
                                    value:
                                        '${product['imported']} ${product['unit']}',
                                    color: AppTheme.successColor,
                                  ),
                                ),
                                Expanded(
                                  child: _buildMovementItem(
                                    label: 'Xuất',
                                    value:
                                        '${product['exported']} ${product['unit']}',
                                    color: AppTheme.warningColor,
                                  ),
                                ),
                                Expanded(
                                  child: _buildMovementItem(
                                    label: 'Tồn',
                                    value:
                                        '${product['remaining']} ${product['unit']}',
                                    color: AppTheme.infoColor,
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
            const SizedBox(height: 16),

            // Low Stock Alert
            if (_reportData['lowStock'].isNotEmpty)
              CustomCard(
                color: AppTheme.errorColor.withOpacity(0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.warning, color: AppTheme.errorColor),
                        SizedBox(width: 8),
                        Text(
                          'Cảnh báo tồn kho thấp',
                          style: TextStyle(
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _reportData['lowStock'].length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final product = _reportData['lowStock'][index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product['name'],
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'SKU: ${product['sku']}',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${product['stock']}/${product['minStock']} ${product['unit']}',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.errorColor,
                                  fontWeight: FontWeight.bold,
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

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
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

  Widget _buildMovementItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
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

  Widget _buildComparisonDetail(
    String label,
    int currentValue,
    int previousValue,
  ) {
    final change = currentValue - previousValue;
    final percentChange = (change / previousValue * 100);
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
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            isPositive ? AppTheme.successColor : AppTheme.errorColor,
          ),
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
}
