import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/constants.dart';
import '../Salary Commission/provider/employee_salary_provider.dart';
import '../Salary Commission/models/employee_salary_model.dart';
import '../Salary Commission/widgets/salary_list_card.dart';
import '../Salary Commission/widgets/salary_statistics_card.dart';
import '../Salary Commission/employee_salary_detail_screen.dart';

import 'package:provider/provider.dart';

class EmployeeSalaryManagementScreen extends StatefulWidget {
  const EmployeeSalaryManagementScreen({Key? key}) : super(key: key);

  @override
  State<EmployeeSalaryManagementScreen> createState() =>
      _EmployeeSalaryManagementScreenState();
}

class _EmployeeSalaryManagementScreenState
    extends State<EmployeeSalaryManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmployeeSalaryProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'Quản lý lương nhân viên',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.black),
            onPressed: _exportReport,
            tooltip: 'Xuất báo cáo',
          ),
        ],
      ),
      body: Consumer<EmployeeSalaryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage ?? 'Đã có lỗi xảy ra',
                    style: const TextStyle(color: Colors.black),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.initialize(),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistics Section
                _buildStatisticsSection(provider),
                const SizedBox(height: 24),

                // Search and Filter
                _buildSearchAndFilter(provider),
                const SizedBox(height: 16),

                // Summary Info
                _buildSummaryInfo(provider),
                const SizedBox(height: 16),

                // Employee List
                _buildEmployeeList(provider),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatisticsSection(EmployeeSalaryProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thống kê tháng này',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SalaryStatisticsCard(
              title: 'Tổng nhân viên',
              value: '${provider.totalEmployees}',
              subtitle: 'Nhân viên',
              icon: Icons.people_outline,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 12),
            SalaryStatisticsCard(
              title: 'Đã thanh toán',
              value: '${provider.paidCount}',
              subtitle: 'Nhân viên',
              icon: Icons.check_circle_outline,
              color: AppTheme.successColor,
            ),
            const SizedBox(width: 12),
            SalaryStatisticsCard(
              title: 'Chờ thanh toán',
              value: '${provider.pendingCount}',
              subtitle: 'Nhân viên',
              icon: Icons.schedule_outlined,
              color: AppTheme.warningColor,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [AppTheme.cardShadow],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng bảng lương tháng này',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(provider.totalPayrollAmount / 1000000).toStringAsFixed(1)} M VND',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.trending_up,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '+12%',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilter(EmployeeSalaryProvider provider) {
    return Column(
      children: [
        // Search bar
        TextField(
          controller: _searchController,
          onChanged: (value) {
            provider.setSearchQuery(value);
          },
          decoration: InputDecoration(
            hintText: 'Tìm kiếm nhân viên...',
            prefixIcon: const Icon(Icons.search, color: AppTheme.textHint),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppTheme.borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.primaryColor, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Filter buttons
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['All', 'Paid', 'Pending', 'Overdue'].map((status) {
              final isSelected = _selectedFilter == status;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Material(
                  color: isSelected ? AppTheme.primaryColor : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedFilter = status;
                      });
                      provider.setFilterStatus(status);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        _getFilterLabel(status),
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryInfo(EmployeeSalaryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hiển thị ${provider.employees.length} nhân viên',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeList(EmployeeSalaryProvider provider) {
    if (provider.employees.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              Icon(
                Icons.person_off_outlined,
                size: 48,
                color: AppTheme.textHint,
              ),
              const SizedBox(height: 16),
              Text(
                'Không tìm thấy nhân viên',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: provider.employees.map((employee) {
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmployeeSalaryDetailScreen(
                  employeeId: employee.employeeId,
                  employeeName: employee.employeeName,
                  position: employee.position,
                ),
              ),
            );
          },
          child: SalaryListCard(
            employee: employee,
            onTap: () => _showSalaryDetails(employee),
            onPaymentTap: () => _processPayment(provider, employee),
          ),
        );
      }).toList(),
    );
  }

  void _showSalaryDetails(EmployeeSalaryInfo employee) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(employee.profileImage),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employee.employeeName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              employee.position,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Salary breakdown
                  const Text(
                    'Chi tiết lương',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSalaryRow(
                    'Lương cơ bản',
                    '${(employee.baseSalary / 1000000).toStringAsFixed(1)}M VND',
                  ),
                  _buildSalaryRow(
                    'Hoa hồng',
                    '${(employee.commission / 1000000).toStringAsFixed(2)}M VND',
                    color: AppTheme.successColor,
                  ),
                  _buildSalaryRow(
                    'Khấu trừ',
                    '-${(employee.deduction / 1000).toStringAsFixed(0)}K VND',
                    color: AppTheme.errorColor,
                  ),
                  Divider(color: AppTheme.borderColor),
                  _buildSalaryRow(
                    'Tổng lương',
                    '${(employee.totalSalary / 1000000).toStringAsFixed(1)}M VND',
                    isBold: true,
                  ),
                  const SizedBox(height: 24),

                  // Attendance
                  const Text(
                    'Chấm công',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAttendanceItem(
                          'Công trong tháng',
                          '${employee.presentDays}/${employee.workDays}',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAttendanceItem(
                          'Tỷ lệ',
                          '${((employee.presentDays / employee.workDays) * 100).toStringAsFixed(0)}%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              _exportEmployeeSalary(employee);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.primaryColor,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.download_outlined,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Material(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              child: const Text(
                                'Đóng',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSalaryRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.scaffoldBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  void _processPayment(
      EmployeeSalaryProvider provider, EmployeeSalaryInfo employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận thanh toán lương'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nhân viên: ${employee.employeeName}'),
            const SizedBox(height: 8),
            Text(
              'Tổng lương: ${(employee.totalSalary / 1000000).toStringAsFixed(1)}M VND',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
                'Bạn có chắc chắn muốn thanh toán lương cho nhân viên này?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          Material(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
                provider.processPayment(employee.employeeId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Thanh toán lương cho ${employee.employeeName} thành công',
                    ),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  'Thanh toán',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đang xuất báo cáo...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _exportEmployeeSalary(EmployeeSalaryInfo employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đang xuất lương của ${employee.employeeName}...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _getFilterLabel(String status) {
    switch (status) {
      case 'Paid':
        return 'Đã thanh toán';
      case 'Pending':
        return 'Chờ xử lý';
      case 'Overdue':
        return 'Quá hạn';
      default:
        return 'Tất cả';
    }
  }
}
