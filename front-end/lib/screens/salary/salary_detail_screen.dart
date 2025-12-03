import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../salary/models/salary_model.dart';
import '../salary/provider/salary_provider.dart';
import 'widgets/salary_card_widget.dart';
import 'widgets/salary_header_widget.dart';
import 'widgets/salary_summary_widget.dart';

/// Refactored Salary Module Screen using Provider
class SalaryModuleScreen extends StatefulWidget {
  const SalaryModuleScreen({Key? key}) : super(key: key);

  @override
  State<SalaryModuleScreen> createState() => _SalaryModuleScreenState();
}

class _SalaryModuleScreenState extends State<SalaryModuleScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize provider data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalaryProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: _buildAppBar(context),
      body: Consumer<SalaryProvider>(
        builder: (context, salaryProvider, _) {
          if (salaryProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            );
          }

          if (salaryProvider.errorMessage != null) {
            return _buildErrorWidget(salaryProvider.errorMessage!);
          }

          return _buildBody(context, salaryProvider);
        },
      ),
    );
  }

  /// Build app bar
  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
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
    );
  }

  /// Build error widget
  Widget _buildErrorWidget(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.errorColor, size: 48),
          const SizedBox(height: 16),
          Text(
            'Lỗi',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.errorColor,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.read<SalaryProvider>().refresh();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Build main body
  Widget _buildBody(BuildContext context, SalaryProvider salaryProvider) {
    return Column(
      children: [
        // Header with month selector and summary
        SalaryHeaderWidget(salaryProvider: salaryProvider),

        // Summary stats
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingMedium,
            vertical: AppConstants.paddingSmall,
          ),
          child: SalarySummaryWidget(summary: salaryProvider.monthlySummary),
        ),

        // Salary list
        Expanded(
          child: _buildSalaryList(context, salaryProvider),
        ),
      ],
    );
  }

  /// Build salary list with filtering
  Widget _buildSalaryList(BuildContext context, SalaryProvider salaryProvider) {
    if (salaryProvider.salaries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_outlined,
                size: 48, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              'Không có dữ liệu lương',
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: salaryProvider.salaries.length,
      itemBuilder: (context, index) {
        final salary = salaryProvider.salaries[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SalaryCardWidget(
            salary: salary,
            onStatusChanged: (newStatus) {
              salaryProvider.updateSalaryStatus(salary.id, newStatus);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cập nhật trạng thái thành công'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
            },
            onViewDetails: () {
              _showSalaryDetailDialog(context, salary);
            },
          ),
        );
      },
    );
  }

  /// Show salary detail dialog
  void _showSalaryDetailDialog(BuildContext context, SalaryRecord salary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Chi tiết Lương - ${salary.employeeName}',
          style: AppTheme.headlineSmall,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Nhân viên', salary.employeeName),
              _buildDetailRow('Chức vụ', salary.role),
              _buildDetailRow(
                  'Công', '${salary.workDays}/${salary.totalDays} ngày'),
              const Divider(thickness: 2),
              _buildDetailRow(
                  'Lương cơ bản', '${salary.baseSalary.toStringAsFixed(0)}đ'),
              _buildDetailRow(
                  'Hoa hồng', '${salary.commission.toStringAsFixed(0)}đ',
                  color: AppTheme.successColor),
              _buildDetailRow('Thưởng', '${salary.bonus.toStringAsFixed(0)}đ',
                  color: AppTheme.successColor),
              _buildDetailRow(
                  'Khấu trừ', '${salary.deduction.toStringAsFixed(0)}đ',
                  color: AppTheme.errorColor),
              const Divider(thickness: 2),
              _buildDetailRow(
                  'Tổng cộng', '${salary.totalSalary.toStringAsFixed(0)}đ',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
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
      ),
    );
  }

  /// Build detail row
  Widget _buildDetailRow(
    String label,
    String value, {
    TextStyle? style,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyMedium),
          Text(
            value,
            style: (style ?? AppTheme.bodyMedium).copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
