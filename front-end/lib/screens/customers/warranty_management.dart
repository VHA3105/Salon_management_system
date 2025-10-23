import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class WarrantyManagementScreen extends StatefulWidget {
  const WarrantyManagementScreen({Key? key}) : super(key: key);

  @override
  State<WarrantyManagementScreen> createState() =>
      _WarrantyManagementScreenState();
}

class _WarrantyManagementScreenState extends State<WarrantyManagementScreen> {
  String _filterStatus = 'Tất cả';

  final List<Map<String, dynamic>> _warranties = [
    {
      'customer': 'Nguyễn Văn A',
      'phone': '0901234567',
      'service': 'Haircut Package Premium',
      'startDate': '01/09/2025',
      'endDate': '01/03/2026',
      'daysLeft': 45,
      'status': 'active',
      'sessions': '5/10',
    },
    {
      'customer': 'Trần Thị B',
      'phone': '0912345678',
      'service': 'Facial Treatment',
      'startDate': '15/08/2025',
      'endDate': '15/11/2025',
      'daysLeft': 15,
      'status': 'expiring',
      'sessions': '8/12',
    },
    {
      'customer': 'Lê Văn C',
      'phone': '0923456789',
      'service': 'Massage Therapy',
      'startDate': '10/07/2025',
      'endDate': '10/10/2025',
      'daysLeft': -5,
      'status': 'expired',
      'sessions': '6/8',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredWarranties = _filterStatus == 'Tất cả'
        ? _warranties
        : _warranties.where((w) {
            if (_filterStatus == 'Còn hạn') return w['status'] == 'active';
            if (_filterStatus == 'Sắp hết') return w['status'] == 'expiring';
            if (_filterStatus == 'Hết hạn') return w['status'] == 'expired';
            return true;
          }).toList();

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
          'Quản lý Bảo hành',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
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
                    label: 'Còn hạn',
                    count: _warranties
                        .where((w) => w['status'] == 'active')
                        .length,
                    color: AppTheme.successColor,
                    icon: Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Sắp hết',
                    count: _warranties
                        .where((w) => w['status'] == 'expiring')
                        .length,
                    color: AppTheme.warningColor,
                    icon: Icons.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Hết hạn',
                    count: _warranties
                        .where((w) => w['status'] == 'expired')
                        .length,
                    color: AppTheme.errorColor,
                    icon: Icons.cancel,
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
                  _buildFilterChip('Còn hạn'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Sắp hết'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Hết hạn'),
                ],
              ),
            ),
          ),

          // Warranties List
          Expanded(
            child: filteredWarranties.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2,
                    message: 'Không có bảo hành nào',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    itemCount: filteredWarranties.length,
                    itemBuilder: (context, index) {
                      final warranty = filteredWarranties[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildWarrantyCard(warranty),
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
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filterStatus == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterStatus = label;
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

  Widget _buildWarrantyCard(Map<String, dynamic> warranty) {
    final status = warranty['status'] as String;
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'active':
        statusColor = AppTheme.successColor;
        statusText = 'Còn hạn';
        statusIcon = Icons.check_circle;
        break;
      case 'expiring':
        statusColor = AppTheme.warningColor;
        statusText = 'Sắp hết';
        statusIcon = Icons.warning;
        break;
      case 'expired':
        statusColor = AppTheme.errorColor;
        statusText = 'Hết hạn';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Không xác định';
        statusIcon = Icons.help;
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with customer info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(AppConstants.defaultAvatar),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            warranty['customer'],
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            warranty['phone'],
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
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

          // Service info
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.medical_services,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  warranty['service'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Warranty details
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngày bắt đầu',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      warranty['startDate'],
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngày hết hạn',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      warranty['endDate'],
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Progress and days left
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_repeat, size: 16, color: statusColor),
                    const SizedBox(width: 8),
                    Text(
                      'Đã sử dụng: ${warranty['sessions']}',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  warranty['daysLeft'] >= 0
                      ? 'Còn ${warranty['daysLeft']} ngày'
                      : 'Quá hạn ${warranty['daysLeft'].abs()} ngày',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone, size: 16),
                  label: const Text('Liên hệ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.info, size: 16),
                  label: const Text('Chi tiết'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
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
