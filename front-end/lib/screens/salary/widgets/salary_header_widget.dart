import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/constants.dart';
import '../provider/salary_provider.dart';
import '../models/salary_model.dart';

class SalaryHeaderWidget extends StatefulWidget {
  final SalaryProvider salaryProvider;
  final void Function(DateTime, SalaryStatus?)? onFilterChanged;

  const SalaryHeaderWidget({
    Key? key,
    required this.salaryProvider,
    this.onFilterChanged,
  }) : super(key: key);

  @override
  State<SalaryHeaderWidget> createState() => _SalaryHeaderWidgetState();
}

class _SalaryHeaderWidgetState extends State<SalaryHeaderWidget> {
  SalaryStatus? _selectedStatus;
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = widget.salaryProvider.selectedMonth;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search and filter row
          _buildSearchAndFilterRow(),
          const SizedBox(height: 16),

          // Month selector and quick actions
          _buildMonthSelectorAndActions(),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterRow() {
    return Row(
      children: [
        // Search field
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm nhân viên...',
                hintStyle: TextStyle(color: Colors.grey[500]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                // Implement search functionality
              },
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Filter button
        PopupMenuButton<SalaryStatus?>(
          icon: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _selectedStatus != null
                  ? _getStatusColor(_selectedStatus!).withOpacity(0.1)
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedStatus != null
                    ? _getStatusColor(_selectedStatus!).withOpacity(0.3)
                    : Colors.grey[200]!,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.filter_list,
                  color: _selectedStatus != null
                      ? _getStatusColor(_selectedStatus!)
                      : Colors.grey[600],
                  size: 20,
                ),
                if (_selectedStatus != null) ...[
                  const SizedBox(width: 4),
                  Text(
                    'Lọc',
                    style: TextStyle(
                      color: _getStatusColor(_selectedStatus!),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          onSelected: (status) {
            setState(() {
              _selectedStatus = status;
            });
            widget.onFilterChanged?.call(_selectedMonth, status);
          },
          itemBuilder: (context) => [
            const PopupMenuItem<SalaryStatus?>(
              value: null,
              child: Row(
                children: [
                  Icon(Icons.clear_all, color: Colors.grey, size: 20),
                  SizedBox(width: 8),
                  Text('Tất cả trạng thái'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            ...SalaryStatus.values.map((status) {
              return PopupMenuItem<SalaryStatus?>(
                value: status,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(status.label),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  Widget _buildMonthSelectorAndActions() {
    return Row(
      children: [
        // Month selector
        Expanded(
          child: _buildMonthSelector(),
        ),
        const SizedBox(width: 12),

        // Quick action buttons
        _buildQuickActionButtons(),
      ],
    );
  }

  Widget _buildMonthSelector() {
    // final months = widget.salaryProvider.availableMonths; // currently unused

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            color: AppTheme.primaryColor,
            onPressed: () => _changeMonth(-1),
          ),
          Expanded(
            child: Center(
              child: Text(
                _formatMonth(_selectedMonth),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            color: AppTheme.primaryColor,
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButtons() {
    return Row(
      children: [
        // Export button
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: IconButton(
            icon: const Icon(Icons.download, size: 20),
            color: Colors.grey[600],
            onPressed: () {
              // Implement export functionality
            },
          ),
        ),
        const SizedBox(width: 8),

        // Refresh button
        Container(
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
          ),
          child: IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            color: AppTheme.primaryColor,
            onPressed: () {
              widget.salaryProvider.refresh();
            },
          ),
        ),
      ],
    );
  }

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
    return '${months[month.month - 1]}, ${month.year}';
  }

  void _changeMonth(int delta) {
    final newMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + delta,
    );
    setState(() {
      _selectedMonth = newMonth;
    });
    widget.onFilterChanged?.call(newMonth, _selectedStatus);
    widget.salaryProvider.changeMonth(newMonth);
  }

  Color _getStatusColor(SalaryStatus status) {
    switch (status) {
      case SalaryStatus.paid:
        return AppTheme.successColor;
      case SalaryStatus.approved:
        return Colors.blue;
      case SalaryStatus.pending:
        return AppTheme.warningColor;
      case SalaryStatus.rejected:
        return AppTheme.errorColor;
    }
  }
}
