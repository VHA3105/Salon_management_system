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
  String _sortBy = 'Mức độ ưu tiên';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _alerts = const [
    {
      'type': 'lowStock',
      'product': 'Serum Vitamin C',
      'sku': 'MP001',
      'currentStock': 5,
      'minStock': 30,
      'category': 'Mỹ phẩm',
      'unit': 'lọ',
      'status': 'critical',
      'priority': 1,
      'date': '2024-01-15',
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
      'priority': 3,
      'date': '2024-01-14',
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
      'priority': 2,
      'date': '2024-01-16',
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
      'priority': 3,
      'date': '2024-01-13',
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
      'priority': 1,
      'date': '2024-01-17',
    },
  ];

  List<Map<String, dynamic>> get _filteredAndSortedAlerts {
    List<Map<String, dynamic>> filtered = _filterType == 'Tất cả'
        ? List.from(_alerts)
        : _alerts.where((a) {
            if (_filterType == 'Tồn kho thấp') return a['type'] == 'lowStock';
            if (_filterType == 'Sắp hết hạn') return a['type'] == 'expiring';
            if (_filterType == 'Hết hàng') return a['type'] == 'outOfStock';
            return true;
          }).toList();

    // Sort alerts
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'Mức độ ưu tiên':
          return a['priority'].compareTo(b['priority']);
        case 'Ngày cảnh báo':
          return b['date'].compareTo(a['date']);
        case 'Tên sản phẩm':
          return a['product'].compareTo(b['product']);
        default:
          return a['priority'].compareTo(b['priority']);
      }
    });

    return filtered;
  }

  Future<void> _refreshAlerts() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sắp xếp theo',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...['Mức độ ưu tiên', 'Ngày cảnh báo', 'Tên sản phẩm']
                  .map((option) {
                return ListTile(
                  leading: Icon(
                    _sortBy == option
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color:
                        _sortBy == option ? AppTheme.primaryColor : Colors.grey,
                  ),
                  title: Text(option),
                  onTap: () {
                    setState(() {
                      _sortBy = option;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleViewDetails(Map<String, dynamic> alert) {
    // TODO: Navigate to product details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Xem chi tiết ${alert['product']}'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  void _handleImportProduct(Map<String, dynamic> alert) {
    // TODO: Navigate to import screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nhập hàng ${alert['product']}'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAlerts = _filteredAndSortedAlerts;

    final criticalCount =
        _alerts.where((a) => a['status'] == 'critical').length;
    final urgentCount = _alerts.where((a) => a['status'] == 'urgent').length;
    final warningCount = _alerts.where((a) => a['status'] == 'warning').length;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cảnh báo Kho hàng',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: [
          if (criticalCount > 0)
            Badge(
              label: Text('$criticalCount'),
              backgroundColor: AppTheme.errorColor,
              child: IconButton(
                icon: const Icon(Icons.warning, color: Colors.black54),
                onPressed: () {
                  setState(() {
                    _filterType = 'Tất cả';
                  });
                },
              ),
            ),
          IconButton(
            icon: const Icon(Icons.sort, color: Colors.black54),
            onPressed: _showSortDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black54),
            onPressed: _refreshAlerts,
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Stats
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    label: 'Nghiêm trọng',
                    count: criticalCount,
                    color: AppTheme.errorColor,
                    icon: Icons.error_outline,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Khẩn cấp',
                    count: urgentCount,
                    color: AppTheme.warningColor,
                    icon: Icons.warning_amber_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Cảnh báo',
                    count: warningCount,
                    color: AppTheme.infoColor,
                    icon: Icons.info_outline,
                  ),
                ),
              ],
            ),
          ),

          // Filters and Sort Info
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              children: [
                Expanded(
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
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _showSortDialog,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _sortBy,
                          style: AppTheme.bodySmall.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_drop_down, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Alerts List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshAlerts,
                    child: filteredAlerts.isEmpty
                        ? const EmptyState(
                            icon: Icons.check_circle_outline,
                            message: 'Không có cảnh báo nào',
                            // Remove subtitle parameter if it doesn't exist in EmptyState
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(
                                AppConstants.paddingMedium),
                            itemCount: filteredAlerts.length,
                            itemBuilder: (context, index) {
                              final alert = filteredAlerts[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildAlertCard(alert),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: criticalCount > 0
          ? FloatingActionButton.extended(
              onPressed: () {
                // Quick action for critical alerts
                final criticalAlerts =
                    _alerts.where((a) => a['status'] == 'critical').toList();
                if (criticalAlerts.isNotEmpty) {
                  _handleImportProduct(criticalAlerts.first);
                }
              },
              backgroundColor: AppTheme.errorColor,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.emergency),
              label: const Text('Xử lý khẩn cấp'),
            )
          : null,
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            count.toString(),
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
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filterType == label;
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterType = selected ? label : 'Tất cả';
        });
      },
      backgroundColor: Colors.white,
      selectedColor: AppTheme.primaryColor,
      side: BorderSide(
        color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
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
        statusIcon = Icons.error_outline;
        break;
      case 'urgent':
        statusColor = AppTheme.warningColor;
        statusText = 'Khẩn cấp';
        statusIcon = Icons.warning_amber_outlined;
        break;
      case 'warning':
        statusColor = AppTheme.infoColor;
        statusText = 'Cảnh báo';
        statusIcon = Icons.info_outline;
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Bình thường';
        statusIcon = Icons.check_circle_outline;
    }

    String alertTitle;
    String alertMessage;
    IconData alertIcon;

    switch (type) {
      case 'lowStock':
        alertIcon = Icons.inventory_2_outlined;
        alertTitle = 'Tồn kho thấp';
        alertMessage =
            'Còn ${alert['currentStock']} ${alert['unit']} (Tối thiểu: ${alert['minStock']})';
        break;
      case 'expiring':
        alertIcon = Icons.calendar_today_outlined;
        alertTitle = 'Sắp hết hạn';
        alertMessage =
            'Hết hạn: ${alert['expiryDate']} (Còn ${alert['daysLeft']} ngày)';
        break;
      case 'outOfStock':
        alertIcon = Icons.remove_shopping_cart_outlined;
        alertTitle = 'Hết hàng';
        alertMessage = 'Sản phẩm đã hết, cần nhập ngay';
        break;
      default:
        alertIcon = Icons.help_outline;
        alertTitle = 'Không xác định';
        alertMessage = '';
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withOpacity(0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status and priority
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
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
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          if (alert['priority'] == 1) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.errorColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Ưu tiên cao',
                                style: TextStyle(
                                  color: AppTheme.errorColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.priority_high,
                  color: statusColor,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Product info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:
                      Icon(alertIcon, color: AppTheme.primaryColor, size: 20),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.infoColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              alert['category'],
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.infoColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'SKU: ${alert['sku']}',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Alert message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: statusColor, size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      alertMessage,
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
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
                    onPressed: () => _handleViewDetails(alert),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Chi tiết'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: const BorderSide(color: AppTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleImportProduct(alert),
                    icon:
                        const Icon(Icons.add_shopping_cart_outlined, size: 16),
                    label: const Text('Nhập hàng'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: statusColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
