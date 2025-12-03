import 'package:flutter/material.dart';
import '../../../widgets/custom_card.dart';
import '../../../utils/app_theme.dart';
import '../models/salary_model.dart';

typedef StatusChangeCallback = void Function(SalaryStatus newStatus);

class SalaryCardWidget extends StatelessWidget {
  final SalaryRecord salary;
  final StatusChangeCallback? onStatusChanged;
  final VoidCallback? onViewDetails;

  const SalaryCardWidget({
    Key? key,
    required this.salary,
    this.onStatusChanged,
    this.onViewDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isPaid = salary.status == SalaryStatus.paid;
    final statusColor = isPaid ? AppTheme.successColor : AppTheme.warningColor;
    final statusText = isPaid ? 'Đã trả' : 'Chưa trả';

    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(salary.avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      salary.employeeName,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      salary.role,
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.infoColor.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Công', style: AppTheme.bodyMedium),
                Text(
                  '${salary.workDays}/${salary.totalDays} ngày',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: salary.workDays == salary.totalDays
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildRow('Lương cơ bản', salary.baseSalary),
          _buildRow('Hoa hồng', salary.commission,
              color: AppTheme.successColor),
          _buildRow('Thưởng', salary.bonus, color: AppTheme.successColor),
          _buildRow('Phạt/Khấu trừ', -salary.deduction,
              color: AppTheme.errorColor),
          const SizedBox(height: 8),
          const Divider(thickness: 2),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng lương',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${salary.totalSalary.toStringAsFixed(0)}đ',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!isPaid)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onViewDetails,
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
                      if (onStatusChanged != null) {
                        onStatusChanged!(SalaryStatus.paid);
                      }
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
              onPressed: onViewDetails,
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

  Widget _buildRow(String label, double amount, {Color? color}) {
    if (amount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.bodyMedium),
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
}
