import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';
import '../../../widgets/widgets.dart';
import 'import_item_row.dart';

class ImportItemsCard extends StatelessWidget {
  final List<Map<String, dynamic>> importItems;
  final VoidCallback onAddPressed;
  final Future<bool> Function(int index) onConfirmDelete;
  final void Function(int index) onDeleteConfirmed;
  final String Function(double) formatPrice;
  final String Function(DateTime) formatDate;
  final int? Function(Map<String, dynamic>) calculateDaysRemaining;
  final Color Function(int?) getStatusColor;
  final Color Function(int?) getExpiryTextColor;

  const ImportItemsCard({
    Key? key,
    required this.importItems,
    required this.onAddPressed,
    required this.onConfirmDelete,
    required this.onDeleteConfirmed,
    required this.formatPrice,
    required this.formatDate,
    required this.calculateDaysRemaining,
    required this.getStatusColor,
    required this.getExpiryTextColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách',
                style: AppTheme.headlineSmall,
              ),
              ElevatedButton.icon(
                onPressed: onAddPressed,
                icon: const Icon(Icons.add, size: 20),
                label: const Text(
                  'Thêm sản phẩm',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 34, 107, 65),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 3,
                  shadowColor:
                      const Color.fromARGB(255, 40, 141, 82).withOpacity(0.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          if (importItems.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: EmptyState(
                icon: Icons.inventory_2,
                message: 'Chưa có sản phẩm nào',
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: importItems.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final item = importItems[index];
                final daysRemaining = calculateDaysRemaining(item);
                return ImportItemRow(
                  item: item,
                  index: index,
                  daysRemaining: daysRemaining,
                  formatPrice: formatPrice,
                  formatDate: formatDate,
                  getStatusColor: getStatusColor,
                  getExpiryTextColor: getExpiryTextColor,
                  onConfirmDelete: () => onConfirmDelete(index),
                  onDeleteConfirmed: () => onDeleteConfirmed(index),
                );
              },
            ),
        ],
      ),
    );
  }
}
