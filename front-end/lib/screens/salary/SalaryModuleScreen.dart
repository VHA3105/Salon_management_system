import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../salary/models/salary_model.dart';
import '../salary/provider/salary_provider.dart';
import 'widgets/salary_card_widget.dart';
import 'widgets/salary_header_widget.dart';
import 'widgets/salary_summary_widget.dart';
import 'widgets/salary_edit_dialog.dart';
import 'widgets/salary_finalize_panel.dart';

class SalaryModuleScreen extends StatefulWidget {
  const SalaryModuleScreen({Key? key}) : super(key: key);

  @override
  State<SalaryModuleScreen> createState() => _SalaryModuleScreenState();
}

class _SalaryModuleScreenState extends State<SalaryModuleScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isSelectMode = false;
  final Set<String> _selectedSalaries = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalaryProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      body: Consumer<SalaryProvider>(
        builder: (context, salaryProvider, _) {
          if (salaryProvider.isLoading) {
            return _buildLoadingScreen();
          }

          if (salaryProvider.errorMessage != null) {
            return _buildErrorScreen(salaryProvider.errorMessage!);
          }

          return _buildMainScreen(context, salaryProvider);
        },
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 2,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Đang tải dữ liệu...',
            style: AppTheme.bodyLarge.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 48,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Có lỗi xảy ra',
              style: AppTheme.headlineMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<SalaryProvider>().refresh();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    side: const BorderSide(color: AppTheme.primaryColor),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Quay lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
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

  Widget _buildMainScreen(BuildContext context, SalaryProvider salaryProvider) {
    final filteredSalaries = _getFilteredSalaries(salaryProvider);

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // App bar
        SliverAppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          pinned: true,
          floating: true,
          title: Text(
            _isSelectMode
                ? 'Đã chọn (${_selectedSalaries.length})'
                : 'Quản lý lương',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          leading: _isSelectMode
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: _exitSelectMode,
                )
              : IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
          actions: _buildAppBarActions(context, salaryProvider),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: Colors.grey[200],
            ),
          ),
        ),

        // Header section
        SliverToBoxAdapter(
          child: SalaryHeaderWidget(
            salaryProvider: salaryProvider,
            onFilterChanged: (month, status) {
              // Handle filter changes
            },
          ),
        ),

        // Summary section
        SliverToBoxAdapter(
          child: SalarySummaryWidget(
            summary: salaryProvider.monthlySummary,
            onViewReport: () {
              // Navigate to report screen
            },
          ),
        ),

        // Salaries list
        if (filteredSalaries.isEmpty)
          SliverToBoxAdapter(
            child: _buildEmptyState(),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final salary = filteredSalaries[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: SalaryCardWidget(
                    salary: salary,
                    isSelectable: _isSelectMode,
                    isSelected: _selectedSalaries.contains(salary.id),
                    onSelect: () => _toggleSalarySelection(salary.id),
                    onStatusChanged: (newStatus) {
                      _updateSalaryStatus(context, salary.id, newStatus);
                    },
                    onViewDetails: () {
                      _showSalaryDetailSheet(context, salary);
                    },
                  ),
                );
              },
              childCount: filteredSalaries.length,
            ),
          ),
      ],
    );
  }

  Widget? _buildFloatingActionButton(BuildContext context) {
    if (_isSelectMode && _selectedSalaries.isNotEmpty) {
      return FloatingActionButton.extended(
        onPressed: () => _batchProcessSalaries(context),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.payment),
        label: Text('Thanh toán (${_selectedSalaries.length})'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
      );
    }

    if (!_isSelectMode) {
      return FloatingActionButton(
        onPressed: () {
          // Navigate to create new salary or other action
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add),
      );
    }

    return null;
  }

  Widget _buildEmptyState() {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inbox_outlined,
              size: 48,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Không có bản ghi lương',
            style: AppTheme.headlineSmall.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Không tìm thấy bản ghi lương nào cho tháng này',
            textAlign: TextAlign.center,
            style: AppTheme.bodyMedium.copyWith(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Action to create new salary
            },
            icon: const Icon(Icons.add),
            label: const Text('Tạo bản ghi mới'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<SalaryRecord> _getFilteredSalaries(SalaryProvider provider) {
    // Implement filter logic based on selected status
    return provider.salaries;
  }

  List<Widget> _buildAppBarActions(
    BuildContext context,
    SalaryProvider provider,
  ) {
    if (_isSelectMode) {
      return [
        IconButton(
          icon: const Icon(Icons.select_all, color: Colors.black),
          onPressed: _toggleSelectAll,
        ),
      ];
    }

    return [
      IconButton(
        icon: const Icon(Icons.more_vert, color: Colors.black),
        onPressed: () {
          _showMoreOptions(context, provider);
        },
      ),
    ];
  }

  void _showSalaryDetailSheet(BuildContext context, SalaryRecord salary) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSalaryDetailBottomSheet(salary),
    );
  }

  Widget _buildSalaryDetailBottomSheet(SalaryRecord salary) {
    String fmt(num v) => v.toDouble().toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(salary.avatar),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        salary.employeeName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        salary.role,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(salary.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor(salary.status).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    salary.status.label,
                    style: TextStyle(
                      color: _getStatusColor(salary.status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Divider(),

          // Detail content (polished)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top stats
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tổng doanh thu',
                                  style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 8),
                              Text('${fmt(salary.totalRevenue)}đ',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tổng nhận',
                                  style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 8),
                              Text('${fmt(salary.totalSalary)}đ',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Breakdown card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow('Phạt', '${fmt(salary.penalty)}đ'),
                        const Divider(),
                        _buildDetailRow('Ngày công',
                            '${salary.workDays}/${salary.totalDays}'),
                        _buildDetailRow('Giờ công', '${salary.workHours} giờ'),
                        _buildDetailRow(
                            'Ca làm',
                            salary.shifts.isNotEmpty
                                ? salary.shifts.join(', ')
                                : '-'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: salary.isLocked
                                    ? Colors.grey[100]
                                    : Colors.green[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                salary.payrollStatus.label,
                                style: TextStyle(
                                  color: salary.isLocked
                                      ? Colors.grey
                                      : Colors.green[800],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (salary.isLocked)
                              const Icon(Icons.lock,
                                  size: 16, color: Colors.grey),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Service breakdown
                  Text('Chi tiết dịch vụ',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (salary.serviceBreakdown.isEmpty)
                    Text('- Không có dịch vụ',
                        style: TextStyle(color: Colors.grey[600]))
                  else
                    Column(
                      children: salary.serviceBreakdown
                          .map((s) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                title: Text(s.serviceName),
                                subtitle: Text(
                                    'Hoa hồng: ${fmt(s.commission)}đ',
                                    style: TextStyle(
                                        color: Colors.grey[600], fontSize: 12)),
                                trailing: Text('${fmt(s.revenue)}đ',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),

                  const SizedBox(height: 16),
                  // Actions: Edit | Finalize | Share
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: salary.isLocked
                              ? null
                              : () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    builder: (ctx) =>
                                        SalaryEditDialog(salary: salary),
                                  );
                                },
                          icon: const Icon(Icons.edit),
                          label: const Text('Chỉnh sửa'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              salary.payrollStatus == PayrollStatus.finalized ||
                                      salary.isLocked
                                  ? null
                                  : () async {
                                      try {
                                        await context
                                            .read<SalaryProvider>()
                                            .finalizeSalary(salary.id);
                                        if (mounted) Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(
                                                content:
                                                    const Text('Đã chốt lương'),
                                                backgroundColor:
                                                    AppTheme.successColor));
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(SnackBar(
                                                content: Text('Lỗi: $e'),
                                                backgroundColor:
                                                    AppTheme.errorColor));
                                      }
                                    },
                          icon: const Icon(Icons.lock),
                          label: const Text('Chốt lương'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              final bytes = await context
                                  .read<SalaryProvider>()
                                  .exportSalaryRecord(salary);
                              final now = DateTime.now();
                              final fileName =
                                  'payroll_${salary.employeeId}_${now.year}${now.month.toString().padLeft(2, '0')}.csv';
                              final tempDir = Directory.systemTemp;
                              final file = File('${tempDir.path}/$fileName');
                              await file.writeAsBytes(bytes);
                              // Share the saved file using share_plus
                              await Share.shareXFiles([XFile(file.path)],
                                  text: 'Báo cáo lương ${salary.employeeName}');
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text('Lỗi khi chia sẻ: $e'),
                                      backgroundColor: AppTheme.errorColor));
                            }
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Chia sẻ'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black87)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _exportCurrentReport(
      BuildContext context, SalaryProvider provider) async {
    try {
      final bytes = await provider.exportCurrentPayrollReport();
      final now = DateTime.now();
      final fileName =
          'payroll_${now.year}${now.month.toString().padLeft(2, '0')}.csv';
      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Báo cáo đã lưu: ${file.path}')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Lỗi khi xuất: $e'),
          backgroundColor: AppTheme.errorColor));
    }
  }

  void _toggleSalarySelection(String salaryId) {
    setState(() {
      if (_selectedSalaries.contains(salaryId)) {
        _selectedSalaries.remove(salaryId);
      } else {
        _selectedSalaries.add(salaryId);
      }
    });
  }

  void _toggleSelectAll() {
    final provider = context.read<SalaryProvider>();
    setState(() {
      if (_selectedSalaries.length == provider.salaries.length) {
        _selectedSalaries.clear();
      } else {
        _selectedSalaries.addAll(provider.salaries.map((salary) => salary.id));
      }
    });
  }

  void _exitSelectMode() {
    setState(() {
      _isSelectMode = false;
      _selectedSalaries.clear();
    });
  }

  void _updateSalaryStatus(
    BuildContext context,
    String salaryId,
    SalaryStatus newStatus,
  ) {
    context.read<SalaryProvider>().updateSalaryStatus(salaryId, newStatus);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Cập nhật trạng thái thành công'),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _batchProcessSalaries(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thanh toán hàng loạt'),
        content: Text(
            'Bạn có chắc muốn thanh toán ${_selectedSalaries.length} bản ghi lương?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processBatchPayment(context);
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _processBatchPayment(BuildContext context) {
    final provider = context.read<SalaryProvider>();
    provider.batchUpdateSalaries(
      _selectedSalaries.toList(),
      SalaryStatus.paid,
    );

    _exitSelectMode();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã thanh toán ${_selectedSalaries.length} bản ghi'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _showMoreOptions(BuildContext context, SalaryProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.select_all),
              title: const Text('Chọn nhiều'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _isSelectMode = true;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Xuất báo cáo'),
              onTap: () {
                Navigator.pop(context);
                _exportCurrentReport(context, provider);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_box),
              title: const Text('Chốt lương'),
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const SalaryFinalizePanel());
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Cài đặt'),
              onTap: () {
                Navigator.pop(context);
                // Settings screen
              },
            ),
          ],
        ),
      ),
    );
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
