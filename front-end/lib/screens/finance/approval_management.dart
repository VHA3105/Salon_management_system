import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class ApprovalManagementScreen extends StatefulWidget {
  const ApprovalManagementScreen({Key? key}) : super(key: key);

  @override
  State<ApprovalManagementScreen> createState() =>
      _ApprovalManagementScreenState();
}

class _ApprovalManagementScreenState extends State<ApprovalManagementScreen> {
  String _filterStatus = 'Tất cả';

  final List<Map<String, dynamic>> _approvals = [
    {
      'type': 'leave',
      'employee': 'Nguyễn Văn A',
      'role': 'Kỹ thuật viên',
      'avatar': AppConstants.defaultAvatar,
      'title': 'Xin nghỉ phép',
      'reason': 'Đi du lịch cùng gia đình',
      'fromDate': '20/10/2025',
      'toDate': '22/10/2025',
      'days': 3,
      'createdDate': '15/10/2025',
      'status': 'pending',
    },
    {
      'type': 'adjustment',
      'employee': 'Trần Thị B',
      'role': 'Quản lý',
      'avatar': AppConstants.defaultAvatar,
      'title': 'Điều chỉnh lương',
      'reason': 'Tăng lương theo thành tích',
      'amount': 2000000,
      'createdDate': '14/10/2025',
      'status': 'pending',
    },
    {
      'type': 'expense',
      'employee': 'Lê Văn C',
      'role': 'Kỹ thuật viên',
      'avatar': AppConstants.defaultAvatar,
      'title': 'Đề xuất chi phí',
      'reason': 'Mua thiết bị làm việc',
      'amount': 5000000,
      'createdDate': '13/10/2025',
      'status': 'approved',
    },
    {
      'type': 'leave',
      'employee': 'Phạm Thị D',
      'role': 'Lễ tân',
      'avatar': AppConstants.defaultAvatar,
      'title': 'Xin nghỉ ốm',
      'reason': 'Bị sốt, cần nghỉ dưỡng',
      'fromDate': '10/10/2025',
      'toDate': '11/10/2025',
      'days': 2,
      'createdDate': '10/10/2025',
      'status': 'rejected',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredApprovals = _filterStatus == 'Tất cả'
        ? _approvals
        : _approvals
            .where((a) => a['status'] == _filterStatus.toLowerCase())
            .toList();

    final pendingCount =
        _approvals.where((a) => a['status'] == 'pending').length;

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
          'Quản lý Phê duyệt',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          if (pendingCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppTheme.warningColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$pendingCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Summary Stats
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    label: 'Chờ duyệt',
                    count: _approvals
                        .where((a) => a['status'] == 'pending')
                        .length,
                    color: AppTheme.warningColor,
                    icon: Icons.pending_actions,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Đã duyệt',
                    count: _approvals
                        .where((a) => a['status'] == 'approved')
                        .length,
                    color: AppTheme.successColor,
                    icon: Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    label: 'Từ chối',
                    count: _approvals
                        .where((a) => a['status'] == 'rejected')
                        .length,
                    color: AppTheme.errorColor,
                    icon: Icons.cancel,
                  ),
                ),
              ],
            ),
          ),

          // Filters
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: 12,
            ),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tất cả'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Pending'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Approved'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Rejected'),
                ],
              ),
            ),
          ),

          // Approvals List
          Expanded(
            child: filteredApprovals.isEmpty
                ? const EmptyState(
                    icon: Icons.approval,
                    message: 'Không có yêu cầu nào',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppConstants.paddingMedium),
                    itemCount: filteredApprovals.length,
                    itemBuilder: (context, index) {
                      final approval = filteredApprovals[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildApprovalCard(approval),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _filterStatus == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterStatus = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildApprovalCard(Map<String, dynamic> approval) {
    final status = approval['status'] as String;
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'pending':
        statusColor = AppTheme.warningColor;
        statusText = 'Chờ duyệt';
        statusIcon = Icons.pending;
        break;
      case 'approved':
        statusColor = AppTheme.successColor;
        statusText = 'Đã duyệt';
        statusIcon = Icons.check_circle;
        break;
      case 'rejected':
        statusColor = AppTheme.errorColor;
        statusText = 'Từ chối';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Không xác định';
        statusIcon = Icons.help;
    }

    IconData typeIcon;
    Color typeColor;
    switch (approval['type']) {
      case 'leave':
        typeIcon = Icons.event_busy;
        typeColor = AppTheme.infoColor;
        break;
      case 'adjustment':
        typeIcon = Icons.trending_up;
        typeColor = AppTheme.warningColor;
        break;
      case 'expense':
        typeIcon = Icons.monetization_on;
        typeColor = AppTheme.successColor;
        break;
      default:
        typeIcon = Icons.description;
        typeColor = AppTheme.textSecondary;
    }

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(approval['avatar']),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      approval['employee'],
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      approval['role'],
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),

          // Type and Title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(typeIcon, color: typeColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  approval['title'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Details based on type
          if (approval['type'] == 'leave') ...[
            _buildDetailRow('Từ ngày', approval['fromDate']),
            _buildDetailRow('Đến ngày', approval['toDate']),
            _buildDetailRow('Số ngày', '${approval['days']} ngày'),
          ] else if (approval['amount'] != null) ...[
            _buildDetailRow(
                'Số tiền', '${approval['amount'].toStringAsFixed(0)}đ',
                valueColor: AppTheme.primaryColor),
          ],
          _buildDetailRow('Lý do', approval['reason']),
          _buildDetailRow('Ngày tạo', approval['createdDate']),

          // Action buttons
          if (status == 'pending') ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _showRejectDialog(approval);
                    },
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Từ chối'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                      side: const BorderSide(color: AppTheme.errorColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showApproveDialog(approval);
                    },
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Phê duyệt'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.successColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showApproveDialog(Map<String, dynamic> approval) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận phê duyệt'),
          content: Text(
            'Xác nhận phê duyệt yêu cầu "${approval['title']}" của ${approval['employee']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  approval['status'] = 'approved';
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã phê duyệt thành công'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
              ),
              child: const Text('Phê duyệt'),
            ),
          ],
        );
      },
    );
  }

  void _showRejectDialog(Map<String, dynamic> approval) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Từ chối yêu cầu'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  'Bạn có chắc muốn từ chối yêu cầu của ${approval['employee']}?'),
              const SizedBox(height: 16),
              CustomTextField(
                controller: reasonController,
                labelText: 'Lý do từ chối',
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  approval['status'] = 'rejected';
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã từ chối yêu cầu'),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor,
              ),
              child: const Text('Từ chối'),
            ),
          ],
        );
      },
    );
  }
}
