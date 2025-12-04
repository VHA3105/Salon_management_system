import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import 'models/employee_salary_model.dart';

class EmployeeSalaryDetailScreen extends StatefulWidget {
  final String employeeId;
  final String employeeName;
  final String position;

  const EmployeeSalaryDetailScreen({
    Key? key,
    required this.employeeId,
    required this.employeeName,
    required this.position,
  }) : super(key: key);

  @override
  State<EmployeeSalaryDetailScreen> createState() =>
      _EmployeeSalaryDetailScreenState();
}

class _EmployeeSalaryDetailScreenState
    extends State<EmployeeSalaryDetailScreen> {
  late DateTime _selectedMonth;
  int _selectedTabIndex = 0;

  // Mock data for the current employee
  late SalaryBreakdown _currentMonthData;
  late CommissionDetail _commissionData;
  List<SalaryBreakdown> _salaryHistory = [];

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    _loadData();
  }

  void _loadData() {
    // Mock data for current month
    _currentMonthData = SalaryBreakdown(
      employeeId: widget.employeeId,
      month: _selectedMonth,
      baseSalary: 5000000,
      allowance: 500000,
      bonus: 1000000,
      commission: 1500000,
      totalEarnings: 8000000,
      insuranceDeduction: 400000,
      taxDeduction: 300000,
      otherDeduction: 200000,
      totalDeduction: 900000,
      netSalary: 7100000,
      notes: 'Lương tháng ${_selectedMonth.month}/${_selectedMonth.year}',
    );

    // Mock commission data
    _commissionData = CommissionDetail(
      employeeId: widget.employeeId,
      month: _selectedMonth,
      serviceRevenue: 15000000,
      commissionRate: 0.1, // 10%
      totalCommission: 1500000,
      items: [
        CommissionItem(
          serviceName: 'Chăm sóc da',
          serviceCount: 10,
          serviceValue: 5000000,
          commissionAmount: 500000,
        ),
        CommissionItem(
          serviceName: 'Triệt lông',
          serviceCount: 8,
          serviceValue: 8000000,
          commissionAmount: 960000,
        ),
        CommissionItem(
          serviceName: 'Massage',
          serviceCount: 5,
          serviceValue: 2000000,
          commissionAmount: 40000,
        ),
      ],
    );

    // Mock salary history
    _salaryHistory = [
      SalaryBreakdown(
        employeeId: widget.employeeId,
        month: DateTime(_selectedMonth.year, _selectedMonth.month - 1),
        baseSalary: 5000000,
        allowance: 500000,
        bonus: 800000,
        commission: 1400000,
        totalEarnings: 7700000,
        insuranceDeduction: 400000,
        taxDeduction: 300000,
        otherDeduction: 200000,
        totalDeduction: 900000,
        netSalary: 6800000,
        notes: 'Tháng trước',
      ),
      SalaryBreakdown(
        employeeId: widget.employeeId,
        month: DateTime(_selectedMonth.year, _selectedMonth.month - 2),
        baseSalary: 5000000,
        allowance: 500000,
        bonus: 900000,
        commission: 1300000,
        totalEarnings: 7700000,
        insuranceDeduction: 400000,
        taxDeduction: 300000,
        otherDeduction: 200000,
        totalDeduction: 900000,
        netSalary: 6800000,
        notes: 'Tháng trước nữa',
      ),
    ];
  }

  void _onMonthChanged(DateTime newMonth) {
    setState(() {
      _selectedMonth = newMonth;
      _loadData();
    });
  }

  void _exportToPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đang tải file PDF...'),
        duration: Duration(seconds: 2),
      ),
    );
    // TODO: Implement PDF export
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
          'Lương & Hoa hồng',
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
            onPressed: _exportToPDF,
            tooltip: 'Tải PDF',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Employee Info Card
            _buildEmployeeInfoCard(),
            const SizedBox(height: 24),

            // Month Selector
            _buildMonthSelector(),
            const SizedBox(height: 24),

            // Tab Navigation
            _buildTabNavigation(),
            const SizedBox(height: 16),

            // Tab Content
            _buildTabContent(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryLight,
                ),
                child: const Icon(
                  Icons.person,
                  color: AppTheme.primaryColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.employeeName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.position,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [AppTheme.cardShadow],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: AppTheme.primaryColor),
            onPressed: () => _onMonthChanged(
              DateTime(_selectedMonth.year, _selectedMonth.month - 1),
            ),
          ),
          Text(
            'Tháng ${_selectedMonth.month}/${_selectedMonth.year}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: AppTheme.primaryColor),
            onPressed: () => _onMonthChanged(
              DateTime(_selectedMonth.year, _selectedMonth.month + 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabNavigation() {
    final tabs = ['Bảng lương', 'Hoa hồng', 'Lịch sử', 'Tải file'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          tabs.length,
          (index) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedTabIndex = index),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _selectedTabIndex == index
                      ? AppTheme.primaryColor
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedTabIndex == index
                        ? AppTheme.primaryColor
                        : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _selectedTabIndex == index
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildSalaryTab();
      case 1:
        return _buildCommissionTab();
      case 2:
        return _buildHistoryTab();
      case 3:
        return _buildExportTab();
      default:
        return const SizedBox.shrink();
    }
  }

  // Tab A: Xem lương theo tháng
  Widget _buildSalaryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSalaryItem('Lương cơ bản', _currentMonthData.baseSalary),
        _buildSalaryItem('Phụ cấp', _currentMonthData.allowance),
        _buildSalaryItem('Thưởng', _currentMonthData.bonus),
        _buildSalaryItem('Hoa hồng', _currentMonthData.commission),
        const Divider(height: 24),
        _buildSalaryItem(
          'Tổng doanh thu',
          _currentMonthData.totalEarnings,
          isBold: true,
          color: AppTheme.successColor,
        ),
        const Divider(height: 24),
        _buildSalaryItem('Bảo hiểm', _currentMonthData.insuranceDeduction),
        _buildSalaryItem('Thuế', _currentMonthData.taxDeduction),
        _buildSalaryItem('Khác', _currentMonthData.otherDeduction),
        const Divider(height: 24),
        _buildSalaryItem(
          'Tổng giảm trừ',
          _currentMonthData.totalDeduction,
          isBold: true,
          color: AppTheme.errorColor,
        ),
        const Divider(height: 24),
        _buildSalaryItem(
          'Lương thực nhận',
          _currentMonthData.netSalary,
          isBold: true,
          color: AppTheme.primaryColor,
          fontSize: 18,
        ),
      ],
    );
  }

  Widget _buildSalaryItem(
    String label,
    double amount, {
    bool isBold = false,
    Color? color,
    double fontSize = 14,
  }) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
          Text(
            '${formatter.format(amount)} ₫',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Tab B: Xem chi tiết hoa hồng dịch vụ
  Widget _buildCommissionTab() {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng hoa hồng',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              Text(
                '${formatter.format(_commissionData.totalCommission)} ₫',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Chi tiết theo dịch vụ',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        ..._commissionData.items.map((item) => _buildCommissionCard(item)),
      ],
    );
  }

  Widget _buildCommissionCard(CommissionItem item) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    final commissionPercent =
        (_commissionData.commissionRate * 100).toStringAsFixed(0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.serviceName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              Text(
                'x${item.serviceCount}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Giá dịch vụ',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '${formatter.format(item.serviceValue)} ₫',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Hoa hồng ($commissionPercent%)',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '${formatter.format(item.commissionAmount)} ₫',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Tab C: Xem lịch sử lương
  Widget _buildHistoryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lương các tháng trước',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        ..._salaryHistory.asMap().entries.map((entry) {
          final index = entry.key;
          final salary = entry.value;
          return _buildHistoryCard(salary, index);
        }),
      ],
    );
  }

  Widget _buildHistoryCard(SalaryBreakdown salary, int index) {
    final formatter = NumberFormat('#,##0', 'vi_VN');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tháng ${salary.month.month}/${salary.month.year}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            Text(
              '${formatter.format(salary.netSalary)} ₫',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHistoryDetailRow(
                  'Lương cơ bản',
                  salary.baseSalary,
                  formatter,
                ),
                _buildHistoryDetailRow(
                  'Phụ cấp',
                  salary.allowance,
                  formatter,
                ),
                _buildHistoryDetailRow(
                  'Thưởng',
                  salary.bonus,
                  formatter,
                ),
                _buildHistoryDetailRow(
                  'Hoa hồng',
                  salary.commission,
                  formatter,
                ),
                const Divider(height: 16),
                _buildHistoryDetailRow(
                  'Tổng doanh thu',
                  salary.totalEarnings,
                  formatter,
                  isBold: true,
                  color: AppTheme.successColor,
                ),
                const SizedBox(height: 8),
                _buildHistoryDetailRow(
                  'Giảm trừ',
                  salary.totalDeduction,
                  formatter,
                  isBold: true,
                  color: AppTheme.errorColor,
                ),
                const Divider(height: 16),
                _buildHistoryDetailRow(
                  'Lương thực nhận',
                  salary.netSalary,
                  formatter,
                  isBold: true,
                  color: AppTheme.primaryColor,
                  fontSize: 16,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryDetailRow(
    String label,
    double amount,
    NumberFormat formatter, {
    bool isBold = false,
    Color? color,
    double fontSize = 12,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: Colors.black,
            ),
          ),
          Text(
            '${formatter.format(amount)} ₫',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Tab D: Tải file
  Widget _buildExportTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tải bảng lương',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        _buildExportButton(
          icon: Icons.picture_as_pdf,
          title: 'Tải PDF',
          subtitle:
              'Bảng lương tháng ${_selectedMonth.month}/${_selectedMonth.year}',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đang tạo file PDF...'),
                duration: Duration(seconds: 2),
              ),
            );
            // TODO: Implement PDF export
          },
        ),
        const SizedBox(height: 12),
        _buildExportButton(
          icon: Icons.table_chart,
          title: 'Tải Excel',
          subtitle: 'Chi tiết đầy đủ theo dịch vụ',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Đang tạo file Excel...'),
                duration: Duration(seconds: 2),
              ),
            );
            // TODO: Implement Excel export
          },
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primaryColor),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'File sẽ được tải về thiết bị của bạn',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExportButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.primaryColor),
          ],
        ),
      ),
    );
  }
}
