import 'package:flutter/material.dart';
import 'package:management/utils/app_theme.dart';
import 'package:management/widgets/custom_card.dart';
import 'package:management/utils/constants.dart';
import 'package:management/widgets/widgets.dart';
import '../models/stock_receipt.dart';

class ReceiptDetailScreen extends StatelessWidget {
  final StockReceipt receipt;

  const ReceiptDetailScreen({Key? key, required this.receipt})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Chi tiết phiếu nhập #${receipt.id}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: _printReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareReceipt,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            // Receipt Info
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Mã phiếu', '#${receipt.id}'),
                  _buildInfoRow('ID Sản phẩm', receipt.productId.toString()),
                  _buildInfoRow('Số lượng nhập', '${receipt.importQuantity}'),
                  _buildInfoRow('Giá gốc', _formatPrice(receipt.priceOriginal)),
                  _buildInfoRow(
                      'Thành tiền',
                      _formatPrice(
                          receipt.importQuantity * receipt.priceOriginal)),
                  _buildInfoRow('Ngày nhập', _formatDate(receipt.dateEntry)),
                  _buildInfoRow('Hạn sử dụng', _formatDate(receipt.exDate)),
                  _buildInfoRow(
                      'Loại phiếu', _getTypeText(receipt.receiptType)),
                  if (receipt.originalReceiptId != null)
                    _buildInfoRow('Phiếu gốc', '#${receipt.originalReceiptId}'),
                  if (receipt.note != null)
                    _buildInfoRow('Ghi chú', receipt.note!),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Product Info (if available)
            if (receipt.product != null) ...[
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thông tin sản phẩm',
                      style: AppTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow('Tên sản phẩm', receipt.product!.name),
                    _buildInfoRow('Mã sản phẩm', receipt.product!.code),
                    if (receipt.product!.unit != null)
                      _buildInfoRow('Đơn vị', receipt.product!.unit!),
                    if (receipt.product!.currentStock != null)
                      _buildInfoRow('Tồn kho hiện tại',
                          receipt.product!.currentStock!.toStringAsFixed(0)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Expiry Info
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Thông tin hạn sử dụng',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  _buildExpiryInfo(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpiryInfo() {
    final now = DateTime.now();
    final daysRemaining = receipt.exDate.difference(now).inDays;
    final isExpired = daysRemaining < 0;
    final isNearExpiry = daysRemaining <= 30;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getExpiryColor(daysRemaining).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _getExpiryColor(daysRemaining)),
      ),
      child: Row(
        children: [
          Icon(
            isExpired ? Icons.warning : Icons.event_available,
            color: _getExpiryColor(daysRemaining),
            size: 40,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isExpired
                      ? 'ĐÃ HẾT HẠN'
                      : isNearExpiry
                          ? 'SẮP HẾT HẠN'
                          : 'CÒN HẠN SỬ DỤNG',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getExpiryColor(daysRemaining),
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isExpired
                      ? 'Hết hạn từ ${daysRemaining.abs()} ngày trước'
                      : 'Còn $daysRemaining ngày',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getExpiryColor(int daysRemaining) {
    if (daysRemaining < 0) return AppTheme.errorColor;
    if (daysRemaining <= 30) return AppTheme.warningColor;
    return AppTheme.successColor;
  }

  String _getTypeText(ReceiptType type) {
    if (type == ReceiptType.newImport) return 'Nhập mới';
    if (type == ReceiptType.additionalImport) return 'Nhập thêm';
    if (type == ReceiptType.correction) return 'Chỉnh sửa';
    if (type == ReceiptType.export) return 'Xuất hàng';
    return type.toString().split('.').last;
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}đ';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _printReceipt() {
    // Implement print functionality
  }

  void _shareReceipt() {
    // Implement share functionality
  }
}
