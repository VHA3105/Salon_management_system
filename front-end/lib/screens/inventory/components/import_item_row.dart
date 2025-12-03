import 'package:flutter/material.dart';
import '../../../utils/app_theme.dart';

typedef ConfirmDeleteCallback = Future<bool> Function();

class ImportItemRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final int? daysRemaining;
  final String Function(double) formatPrice;
  final String Function(DateTime) formatDate;
  final Color Function(int?) getStatusColor;
  final Color Function(int?) getExpiryTextColor;
  final ConfirmDeleteCallback onConfirmDelete;
  final VoidCallback onDeleteConfirmed;

  const ImportItemRow({
    Key? key,
    required this.item,
    required this.index,
    required this.daysRemaining,
    required this.formatPrice,
    required this.formatDate,
    required this.getStatusColor,
    required this.getExpiryTextColor,
    required this.onConfirmDelete,
    required this.onDeleteConfirmed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('import_item_${item['productId']}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppTheme.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await onConfirmDelete();
      },
      onDismissed: (direction) {
        onDeleteConfirmed();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: getStatusColor(daysRemaining),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['productName'],
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mã: ${item['productCode']} • ID: ${item['productId']}',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SL: ${item['importQuantity']} × ${formatPrice(item['priceOriginal'])}',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'HSD: ${formatDate(item['exDate'])}',
                        style: AppTheme.bodySmall.copyWith(
                          color: getExpiryTextColor(daysRemaining),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (daysRemaining != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: getStatusColor(daysRemaining),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            daysRemaining! > 0
                                ? 'Còn $daysRemaining ngày'
                                : 'Hết hạn',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatPrice(item['importQuantity'] * item['priceOriginal']),
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                  onPressed: onDeleteConfirmed,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Xóa sản phẩm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
