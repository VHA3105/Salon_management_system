import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/constants.dart';
import '../provider/salary_provider.dart';

/// Salary Header Widget - Month selector and controls
class SalaryHeaderWidget extends StatelessWidget {
  final SalaryProvider salaryProvider;

  const SalaryHeaderWidget({
    Key? key,
    required this.salaryProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      color: Colors.white,
      child: Column(
        children: [
          // Month selector dropdown
          _buildMonthSelector(context),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Build month selector dropdown
  Widget _buildMonthSelector(BuildContext context) {
    final months = salaryProvider.availableMonths.isEmpty
        ? _getDefaultMonths()
        : salaryProvider.availableMonths;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
      ),
      child: DropdownButton<DateTime>(
        value: salaryProvider.selectedMonth,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
        items: months.map((month) {
          return DropdownMenuItem<DateTime>(
            value: month,
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    color: AppTheme.primaryColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  _formatMonth(month),
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            salaryProvider.changeMonth(value);
          }
        },
      ),
    );
  }

  /// Format month for display
  String _formatMonth(DateTime month) {
    final months = [
      'Tháng 1',
      'Tháng 2',
      'Tháng 3',
      'Tháng 4',
      'Tháng 5',
      'Tháng 6',
      'Tháng 7',
      'Tháng 8',
      'Tháng 9',
      'Tháng 10',
      'Tháng 11',
      'Tháng 12',
    ];
    return '${months[month.month - 1]}/${month.year}';
  }

  /// Get default months for fallback
  List<DateTime> _getDefaultMonths() {
    final now = DateTime.now();
    return List.generate(
      12,
      (index) => DateTime(now.year, now.month - index),
    ).reversed.toList();
  }
}
