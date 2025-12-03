import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../utils/constants.dart';
import '../models/salary_model.dart';

class SalarySummaryWidget extends StatelessWidget {
  final SalarySummary summary;
  final VoidCallback? onViewReport;

  const SalarySummaryWidget({
    Key? key,
    required this.summary,
    this.onViewReport,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final total = summary.grandTotal;
    final paidPercent = total > 0 ? summary.totalPaid / total : 0.0;
    final pendingPercent = total > 0 ? summary.totalPending / total : 0.0;
    final approvedPercent = total > 0 ? summary.totalApproved / total : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with title and view report button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tổng quan lương',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
              ),
              if (onViewReport != null)
                TextButton.icon(
                  onPressed: onViewReport,
                  icon: const Icon(Icons.bar_chart, size: 16),
                  label: const Text('Xem báo cáo'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary stats in grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.8,
            children: [
              _buildStatCard(
                context,
                'Tổng chi phí',
                summary.grandTotal,
                Icons.account_balance_wallet,
                AppTheme.primaryColor,
                '${summary.employeeCount} NV',
              ),
              _buildStatCard(
                context,
                'Đã thanh toán',
                summary.totalPaid,
                Icons.check_circle,
                AppTheme.successColor,
                '${(paidPercent * 100).toStringAsFixed(1)}%',
              ),
              _buildStatCard(
                context,
                'Chờ thanh toán',
                summary.totalPending,
                Icons.pending_actions,
                AppTheme.warningColor,
                '${(pendingPercent * 100).toStringAsFixed(1)}%',
              ),
              _buildStatCard(
                context,
                'Đã duyệt',
                summary.totalApproved,
                Icons.verified,
                Colors.blue,
                '${(approvedPercent * 100).toStringAsFixed(1)}%',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Distribution chart
          _buildDistributionChart(
            context,
            paidPercent,
            pendingPercent,
            approvedPercent,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    num amount,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${amount.toDouble().toStringAsFixed(0).replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                )}đ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionChart(
    BuildContext context,
    double paidPercent,
    double pendingPercent,
    double approvedPercent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phân bổ chi phí',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
        ),
        const SizedBox(height: 8),

        // Chart bars
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              if (paidPercent > 0)
                Expanded(
                  flex: (paidPercent * 100).round(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        bottomLeft: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              if (approvedPercent > 0)
                Expanded(
                  flex: (approvedPercent * 100).round(),
                  child: Container(
                    color: Colors.blue,
                  ),
                ),
              if (pendingPercent > 0)
                Expanded(
                  flex: (pendingPercent * 100).round(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildLegendItem(
              'Đã trả',
              AppTheme.successColor,
              paidPercent,
            ),
            _buildLegendItem(
              'Đã duyệt',
              Colors.blue,
              approvedPercent,
            ),
            _buildLegendItem(
              'Chờ thanh toán',
              AppTheme.warningColor,
              pendingPercent,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, double percent) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$label (${(percent * 100).toStringAsFixed(1)}%)',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
