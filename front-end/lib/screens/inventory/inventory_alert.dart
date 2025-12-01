import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class InventoryAlertScreen extends StatefulWidget {
  const InventoryAlertScreen({Key? key}) : super(key: key);

  @override
  State<InventoryAlertScreen> createState() => _InventoryAlertScreenState();
}

class _InventoryAlertScreenState extends State<InventoryAlertScreen> {
  String _filterType = 'Tất cả';

  final List<Map<String, dynamic>> _alerts = [
    {
      'type': 'lowStock',
      'product': 'Serum Vitamin C',
      'sku': 'MP001',
      'currentStock': 5,
      'minStock': 30,
      'category': 'Mỹ phẩm',
      'unit': 'lọ',
      'status': 'critical',
    },
    {
      'type': 'lowStock',
      'product': 'Dầu gội Kerasys',
      'sku': 'DG001',
      'currentStock': 55,
      'minStock': 50,
      'category': 'Dầu gội',
      'unit': 'chai',
      'status': 'warning',
    },
    {
      'type': 'expiring',
      'product': 'Mặt nạ Collagen',
      'sku': 'MP002',
      'currentStock': 80,
      'expiryDate': '25/11/2025',
      'daysLeft': 8,
      'category': 'Mỹ phẩm',
      'unit': 'hộp',
      'status': 'urgent',
    },
    {
      'type': 'expiring',
      'product': 'Kem dưỡng da',
      'sku': 'MP003',
      'currentStock': 40,
      'expiryDate': '15/12/2025',
      'daysLeft': 28,
      'category': 'Mỹ phẩm',
      'unit': 'tuýp',
      'status': 'warning',
    },
    {
      'type': 'outOfStock',
      'product': 'Khăn mặt',
      'sku': 'VD002',
      'currentStock': 0,
      'minStock': 100,
      'category': 'Vật dụng',
      'unit': 'cái',
      'status': 'critical',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredAlerts = _filterType == 'Tất cả'
        ? _alerts
        : _alerts.where((a) {
            if (_filterType == 'Tồn kho thấp') return a['type'] == 'lowStock';
            if (_filterType == 'Sắp hết hạn') return a['type'] == 'expiring';
            if (_filterType == 'Hết hàng') return a['type'] == 'outOfStock';
            return true;
          }).toList();

    final criticalCount =
        _alerts.where((a) => a['status'] == 'critical').length;
    final urgentCount = _alerts.where((a) => a['status'] == 'urgent').length;
    final warningCount = _alerts.where((a) => a['status'] == 'warning').length;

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
          'Cảnh báo Kho hàng',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          if (criticalCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppTheme.errorColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$criticalCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Summary Stats
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    label: 'Nghiêm trọng',
                    count: criticalCount,
                    color: AppTheme.errorColor,
                    icon: Icons.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Khẩn cấp',
                    count: urgentCount,
                    color: AppTheme.warningColor,
                    icon: Icons.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Cảnh báo',
                    count: warningCount,
                    color: AppTheme.infoColor,
                    icon: Icons.info,
                  ),
                ),
              ],
            ),
          ),

          // Filters
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: 12,
            ),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tất cả'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Tồn kho thấp'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Sắp hết hạn'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Hết hàng'),
                ],
              ),
            ),
          ),

          // Alerts List
          Expanded(
            child: filteredAlerts.isEmpty
                ? const EmptyState(
                    icon: Icons.check_circle,
                    message: 'Không có cảnh báo nào',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    itemCount: filteredAlerts.length,
                    itemBuilder: (context, index) {
                      final alert = filteredAlerts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildAlertCard(alert),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required Color color,
    required IconData icon,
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
            '$count',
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

  Widget _buildFilterChip(String label) {
    final isSelected = _filterType == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(Map<String, dynamic> alert) {
    final type = alert['type'] as String;
    final status = alert['status'] as String;

    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'critical':
        statusColor = AppTheme.errorColor;
        statusText = 'Nghiêm trọng';
        statusIcon = Icons.error;
        break;
      case 'urgent':
        statusColor = AppTheme.warningColor;
        statusText = 'Khẩn cấp';
        statusIcon = Icons.warning;
        break;
      case 'warning':
        statusColor = AppTheme.infoColor;
        statusText = 'Cảnh báo';
        statusIcon = Icons.info;
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Bình thường';
        statusIcon = Icons.check_circle;
    }

    String alertTitle;
    String alertMessage;
    IconData alertIcon;

    switch (type) {
      case 'lowStock':
        alertIcon = Icons.inventory;
        alertTitle = 'Tồn kho thấp';
        alertMessage =
            'Còn ${alert['currentStock']} ${alert['unit']} (Tối thiểu: ${alert['minStock']})';
        break;
      case 'expiring':
        alertIcon = Icons.calendar_today;
        alertTitle = 'Sắp hết hạn';
        alertMessage =
            'Hết hạn: ${alert['expiryDate']} (Còn ${alert['daysLeft']} ngày)';
        break;
      case 'outOfStock':
        alertIcon = Icons.remove_shopping_cart;
        alertTitle = 'Hết hàng';
        alertMessage = 'Sản phẩm đã hết, cần nhập ngay';
        break;
      default:
        alertIcon = Icons.help;
        alertTitle = 'Không xác định';
        alertMessage = '';
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(statusIcon, color: statusColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alertTitle,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),

          // Product info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(alertIcon, color: AppTheme.primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert['product'],
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.infoColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            alert['category'],
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.infoColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'SKU: ${alert['sku']}',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Alert message
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: statusColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: statusColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    alertMessage,
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // View product details
                  },
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('Chi tiết'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to import screen
                  },
                  icon: const Icon(Icons.add_shopping_cart, size: 16),
                  label: const Text('Nhập hàng'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
