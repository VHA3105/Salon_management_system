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

          // Detail content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Add detailed salary breakdown here
                  // ...
                ],
              ),
            ),
          ),
        ],
      ),
    );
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
                // Export functionality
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
