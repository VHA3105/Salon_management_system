import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class SalaryDetailScreen extends StatefulWidget {
  const SalaryDetailScreen({Key? key}) : super(key: key);

  @override
  State<SalaryDetailScreen> createState() => _SalaryDetailScreenState();
}

class _SalaryDetailScreenState extends State<SalaryDetailScreen> {
  String _selectedMonth = 'Tháng 10/2025';
  final List<String> _months = [
    'Tháng 12/2025',
    'Tháng 11/2025',
    'Tháng 10/2025',
    'Tháng 9/2025',
    'Tháng 8/2025',
  ];

  // In a real app, this would be fetched from a backend or provider based on _selectedMonth
  List<Map<String, dynamic>> _salaryList = [
    {
      'name': 'Nguyễn Văn A',
      'role': 'Kỹ thuật viên',
      'avatar': AppConstants.defaultAvatar,
      'baseSalary': 8000000,
      'commission': 2500000,
      'bonus': 500000,
      'deduction': 200000,
      'totalSalary': 10800000,
      'workDays': 26,
      'totalDays': 26,
      'status': 'paid',
    },
    {
      'name': 'Trần Thị B',
      'role': 'Quản lý',
      'avatar': AppConstants.defaultAvatar,
      'baseSalary': 15000000,
      'commission': 0,
      'bonus': 1000000,
      'deduction': 0,
      'totalSalary': 16000000,
      'workDays': 26,
      'totalDays': 26,
      'status': 'paid',
    },
    {
      'name': 'Lê Văn C',
      'role': 'Kỹ thuật viên',
      'avatar': AppConstants.defaultAvatar,
      'baseSalary': 7000000,
      'commission': 1800000,
      'bonus': 0,
      'deduction': 500000,
      'totalSalary': 8300000,
      'workDays': 24,
      'totalDays': 26,
      'status': 'pending',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final totalPaid = _salaryList
        .where((s) => s['status'] == 'paid')
        .fold(0.0, (sum, item) => sum + item['totalSalary']);
    final totalPending = _salaryList
        .where((s) => s['status'] == 'pending')
        .fold(0.0, (sum, item) => sum + item['totalSalary']);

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
          'Chi tiết Lương',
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
          // Month Selector and Summary
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: Colors.white,
            child: Column(
              children: [
                // Month selector
                DropdownButtonFormField<String>(
                  value: _selectedMonth,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.primaryLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.arrow_drop_down,
                      color: AppTheme.primaryColor),
                  items: _months.map((month) {
                    return DropdownMenuItem<String>(
                      value: month,
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          Text(month,
                              style: AppTheme.headlineSmall
                                  .copyWith(color: AppTheme.primaryColor)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedMonth = value;
                        // TODO: Fetch salary data for selected month from provider/service
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Summary stats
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
                            const Icon(Icons.check_circle,
                                color: AppTheme.successColor, size: 24),
                            const SizedBox(height: 8),
                            const Text(
                              'Đã trả',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${totalPaid.toStringAsFixed(0)}đ',
                              style: const TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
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
                          color: AppTheme.warningColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.pending,
                                color: AppTheme.warningColor, size: 24),
                            const SizedBox(height: 8),
                            const Text(
                              'Chưa trả',
                              style: TextStyle(
                                color: AppTheme.warningColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${totalPending.toStringAsFixed(0)}đ',
                              style: const TextStyle(
                                color: AppTheme.warningColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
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

          // Salary List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              itemCount: _salaryList.length,
              itemBuilder: (context, index) {
                final salary = _salaryList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildSalaryCard(salary),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalaryCard(Map<String, dynamic> salary) {
    final isPaid = salary['status'] == 'paid';
    final statusColor = isPaid ? AppTheme.successColor : AppTheme.warningColor;
    final statusText = isPaid ? 'Đã trả' : 'Chưa trả';

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with employee info
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(salary['avatar']),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salary['name'],
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      salary['role'],
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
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
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Attendance
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.infoColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Công',
                  style: AppTheme.bodyMedium,
                ),
                Text(
                  '${salary['workDays']}/${salary['totalDays']} ngày',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: salary['workDays'] == salary['totalDays']
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Salary breakdown
          _buildSalaryRow('Lương cơ bản', salary['baseSalary'].toDouble()),
          _buildSalaryRow('Hoa hồng', salary['commission'].toDouble(),
              color: AppTheme.successColor),
          _buildSalaryRow('Thưởng', salary['bonus'].toDouble(),
              color: AppTheme.successColor),
          _buildSalaryRow('Phạt/Khấu trừ', -salary['deduction'].toDouble(),
              color: AppTheme.errorColor),
          const SizedBox(height: 8),
          const Divider(thickness: 2),
          const SizedBox(height: 8),

          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng lương',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${salary['totalSalary'].toStringAsFixed(0)}đ',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Actions
          if (!isPaid)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showSalaryDetailDialog(salary);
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
                      _showPaySalaryConfirmation(salary);
                    },
                    icon: const Icon(Icons.payment, size: 16),
                    label: const Text('Trả lương'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            )
          else
            ElevatedButton.icon(
              onPressed: () {
                _showSalaryDetailDialog(salary);
              },
              icon: const Icon(Icons.receipt_long, size: 16),
              label: const Text('Xem phiếu lương'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSalaryRow(String label, double amount, {Color? color}) {
    if (amount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodyMedium,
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

  void _showSalaryDetailDialog(Map<String, dynamic> salary) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Chi tiết lương - ${salary['name']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  icon: Icons.calendar_today,
                  label: 'Tháng',
                  value: _selectedMonth,
                ),
                InfoRow(
                  icon: Icons.event_available,
                  label: 'Số ngày công',
                  value: '${salary['workDays']}/${salary['totalDays']}',
                ),
                const Divider(),
                _buildSalaryRow(
                    'Lương cơ bản', salary['baseSalary'].toDouble()),
                _buildSalaryRow('Hoa hồng', salary['commission'].toDouble()),
                _buildSalaryRow('Thưởng', salary['bonus'].toDouble()),
                _buildSalaryRow(
                    'Phạt/Khấu trừ', -salary['deduction'].toDouble()),
                const Divider(),
                _buildSalaryRow('Tổng cộng', salary['totalSalary'].toDouble(),
                    color: AppTheme.primaryColor),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  void _showPaySalaryConfirmation(Map<String, dynamic> salary) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận trả lương'),
          content: Text(
            'Xác nhận trả lương ${salary['totalSalary'].toStringAsFixed(0)}đ cho ${salary['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  salary['status'] = 'paid';
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã trả lương thành công'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              child: const Text('Xác nhận'),
            ),
          ],
        );
      },
    );
  }
}
