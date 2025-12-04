import 'package:flutter/material.dart';
import '../../widgets/custom_card.dart';
import './salary_report.dart';
import './performance_report.dart';
import './inventory_report.dart';
import './financial_report.dart';
import './feature_statistics_screen.dart';
import './appointments_report.dart';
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
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 18, color: AppTheme.primaryColor),
                              SizedBox(width: 8),
                              Text(
                                'Tháng 10/2025',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Icon(Icons.expand_more,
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

                // Thêm các báo cáo chức năng (thống kê nhanh)
                _buildReportCard(
                  context,
                  title: 'Báo cáo Lịch hẹn',
                  subtitle: 'Tỷ lệ hoàn thành, hủy bỏ, đặt mới',
                  icon: Icons.calendar_month,
                  color: Colors.pink,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AppointmentsReportScreen(),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng', '1.2k', Colors.pink),
                    _buildStatItem('Hoàn thành', '980', Colors.green),
                    _buildStatItem('Huỷ', '40', Colors.red),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Khách hàng',
                  subtitle: 'Số lượng, phát triển, giữ chân',
                  icon: Icons.people,
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Khách hàng',
                          data: {
                            'metrics': {
                              'Tổng KH': 180,
                              'Mới': 24,
                              'Quay lại': 156
                            },
                            'top': [
                              {
                                'title': 'Kênh tốt nhất',
                                'subtitle': 'Facebook',
                                'value': '72'
                              },
                              {
                                'title': 'Tuổi trung bình',
                                'subtitle': '28',
                                'value': ''
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng KH', '180', Colors.orange),
                    _buildStatItem('Mới', '24', Colors.green),
                    _buildStatItem('Quay lại', '156', Colors.blue),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Sản phẩm',
                  subtitle: 'Tồn kho, luân chuyển, bán chạy',
                  icon: Icons.inventory_2,
                  color: Colors.deepPurple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Sản phẩm',
                          data: {
                            'metrics': {
                              'Tồn kho': '85M',
                              'Sản phẩm': 145,
                              'Bán chạy': 12
                            },
                            'top': [
                              {
                                'title': 'Dầu gội Kerasys',
                                'subtitle': 'DG001',
                                'value': '150 xuất'
                              },
                              {
                                'title': 'Serum Vitamin C',
                                'subtitle': 'MP001',
                                'value': '75 xuất'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Giá trị', '85M', Colors.deepPurple),
                    _buildStatItem('Sản phẩm', '145', Colors.blue),
                    _buildStatItem('Bán chạy', '12', Colors.green),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Dịch vụ',
                  subtitle: 'Số lượt, doanh thu theo dịch vụ',
                  icon: Icons.spa,
                  color: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Dịch vụ',
                          data: {
                            'metrics': {
                              'Tổng lượt': 450,
                              'Doanh thu': '250M',
                              'TB/lượt': '555k'
                            },
                            'top': [
                              {
                                'title': 'Haircut & Styling',
                                'subtitle': '120 lượt',
                                'value': '72M'
                              },
                              {
                                'title': 'Facial Treatment',
                                'subtitle': '85 lượt',
                                'value': '68M'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng lượt', '450', Colors.teal),
                    _buildStatItem('Doanh thu', '250M', Colors.green),
                    _buildStatItem('TB/Khách', '555K', Colors.orange),
                  ],
                ),
                const SizedBox(height: 16),

                _buildReportCard(
                  context,
                  title: 'Báo cáo Ca làm',
                  subtitle: 'Check-in/out, tổng giờ, vắng',
                  icon: Icons.access_time,
                  color: Colors.indigo,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Ca làm',
                          data: {
                            'metrics': {
                              'Tổng giờ': 1200,
                              'Check-in': 320,
                              'Vắng': 8
                            },
                            'top': [
                              {
                                'title': 'KTV năng suất',
                                'subtitle': 'Nguyễn Văn A',
                                'value': '65 dịch vụ'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng giờ', '1200', Colors.indigo),
                    _buildStatItem('Check-in', '320', Colors.green),
                    _buildStatItem('Vắng', '8', Colors.red),
                  ],
                ),
                const SizedBox(height: 16),

                // Báo cáo Khách hàng
                _buildReportCard(
                  context,
                  title: 'Báo cáo Khách hàng',
                  subtitle: 'Số lượng, phân tích, doanh thu từ khách',
                  icon: Icons.person,
                  color: Colors.amber,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Khách hàng',
                          data: {
                            'metrics': {
                              'Tổng KH': 580,
                              'KH mới': 45,
                              'KH VIP': 120
                            },
                            'top': [
                              {
                                'title': 'Khách hàng cao giá trị nhất',
                                'subtitle': 'Trần Thị B',
                                'value': '45M'
                              },
                              {
                                'title': 'Kênh tuyển sinh tốt nhất',
                                'subtitle': 'Facebook',
                                'value': '180'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng', '580', Colors.amber),
                    _buildStatItem('Mới', '45', Colors.green),
                    _buildStatItem('VIP', '120', Colors.purple),
                  ],
                ),
                const SizedBox(height: 16),

                // Báo cáo Nhân viên
                _buildReportCard(
                  context,
                  title: 'Báo cáo Nhân viên',
                  subtitle: 'Hiệu suất, doanh thu, chuyên cần',
                  icon: Icons.people_alt,
                  color: Colors.cyan,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Nhân viên',
                          data: {
                            'metrics': {
                              'Tổng NV': 15,
                              'Online': 12,
                              'Doanh thu': '250M'
                            },
                            'top': [
                              {
                                'title': 'Nhân viên xuất sắc',
                                'subtitle': 'Nguyễn Văn A',
                                'value': '65 dịch vụ'
                              },
                              {
                                'title': 'Doanh thu cao nhất',
                                'subtitle': 'Trần Thị B',
                                'value': '50M'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng NV', '15', Colors.cyan),
                    _buildStatItem('Online', '12', Colors.green),
                    _buildStatItem('Doanh thu', '250M', Colors.amber),
                  ],
                ),
                const SizedBox(height: 16),

                // Báo cáo Lịch sử hoạt động
                _buildReportCard(
                  context,
                  title: 'Báo cáo Lịch sử hoạt động',
                  subtitle: 'Ghi nhận các sự kiện, thay đổi dữ liệu',
                  icon: Icons.history,
                  color: Colors.blueGrey,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FeatureStatisticsScreen(
                          title: 'Báo cáo Lịch sử hoạt động',
                          data: {
                            'metrics': {
                              'Tổng sự kiện': 850,
                              'Hôm nay': 125,
                              'Người dùng': 18
                            },
                            'top': [
                              {
                                'title': 'Hoạt động phổ biến',
                                'subtitle': 'Tạo hóa đơn',
                                'value': '320'
                              },
                              {
                                'title': 'Người hoạt động nhiều nhất',
                                'subtitle': 'Admin',
                                'value': '280'
                              },
                            ],
                          },
                        ),
                      ),
                    );
                  },
                  stats: [
                    _buildStatItem('Tổng sự kiện', '850', Colors.blueGrey),
                    _buildStatItem('Hôm nay', '125', Colors.blue),
                    _buildStatItem('Người dùng', '18', Colors.green),
                  ],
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
