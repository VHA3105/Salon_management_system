import 'package:flutter/material.dart';
import '../../widgets/custom_card.dart';
import './salary_report.dart';
import './performance_report.dart';
import './inventory_report.dart';
import './financial_report.dart';
import '../../utils/app_theme.dart';

class ReportListScreen extends StatelessWidget {
  const ReportListScreen({Key? key}) : super(key: key);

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
          'Báo cáo',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: AppTheme.primaryColor),
            onPressed: () {
              // Download all reports
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header với bộ lọc
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      _showPeriodFilter(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 18, color: AppTheme.primaryColor),
                              const SizedBox(width: 8),
                              Text(
                                'Tháng 10/2025',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const Icon(Icons.expand_more,
                              size: 18, color: AppTheme.primaryColor),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.filter_list,
                      color: AppTheme.primaryColor),
                  onPressed: () {
                    _showFilterOptions(context);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Danh sách báo cáo
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildReportCard(
                  context,
                  title: 'Báo cáo Tài chính',
                  subtitle: 'Doanh thu, chi phí, lợi nhuận',
                  icon: Icons.attach_money,
                  color: AppTheme.primaryColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FinancialReportScreen(),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Doanh thu', '230M', AppTheme.successColor),
                    _buildStatItem('Chi phí', '185M', AppTheme.errorColor),
                    _buildStatItem('Lợi nhuận', '45M', AppTheme.warningColor),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Kho hàng',
                  subtitle: 'Tồn kho, nhập xuất, cảnh báo',
                  icon: Icons.inventory_2,
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const InventoryReportScreen(),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Giá trị', '85M', Colors.deepPurple),
                    _buildStatItem('Sản phẩm', '145', Colors.blue),
                    _buildStatItem('Cảnh báo', '2', Colors.orange),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Hiệu suất',
                  subtitle: 'Dịch vụ, KTV, khách hàng',
                  icon: Icons.trending_up,
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PerformanceReportScreen(),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Doanh thu', '250M', Colors.green),
                    _buildStatItem('Dịch vụ', '450', Colors.blue),
                    _buildStatItem('Khách hàng', '180', Colors.purple),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Lương',
                  subtitle: 'Chi lương, hoa hồng, thưởng',
                  icon: Icons.payments,
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SalaryReportScreen(),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng chi', '147M', Colors.blue),
                    _buildStatItem('Nhân viên', '15', Colors.grey),
                    _buildStatItem('Hoa hồng', '18M', Colors.green),
                  ],
                ),
                const SizedBox(height: 16),

                // Các báo cáo khác có thể thêm sau
                CustomCard(
                  onTap: () {
                    // TODO: Thêm báo cáo khách hàng
                  },
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.people, color: Colors.orange),
                    ),
                    title: const Text(
                      'Báo cáo Khách hàng',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Phân tích khách hàng, doanh thu'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Sắp ra mắt',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                CustomCard(
                  onTap: () {
                    // TODO: Thêm báo cáo lịch hẹn
                  },
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.pink.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          const Icon(Icons.calendar_month, color: Colors.pink),
                    ),
                    title: const Text(
                      'Báo cáo Lịch hẹn',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('Tỷ lệ hoàn thành, hủy bỏ'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Sắp ra mắt',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required List<Widget> stats,
  }) {
    return CustomCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stats,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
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
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showPeriodFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Chọn kỳ báo cáo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildPeriodOption('Hôm nay'),
              _buildPeriodOption('Tuần này'),
              _buildPeriodOption('Tháng này'),
              _buildPeriodOption('Quý này'),
              _buildPeriodOption('Năm nay'),
              _buildPeriodOption('Tuỳ chỉnh'),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPeriodOption(String text) {
    return ListTile(
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // Handle period selection
      },
    );
  }

  void _showFilterOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tùy chọn bộ lọc'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                title: const Text('Hiển thị biểu đồ'),
                value: true,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('Tự động làm mới'),
                value: false,
                onChanged: (value) {},
              ),
              CheckboxListTile(
                title: const Text('Xuất báo cáo tự động'),
                value: false,
                onChanged: (value) {},
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Áp dụng'),
            ),
          ],
        );
      },
    );
  }
}
