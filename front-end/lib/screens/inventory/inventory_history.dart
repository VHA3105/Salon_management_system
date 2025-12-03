import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../inventory/models/stock_receipt.dart';
import '../../services/inventory_service.dart';
import 'screens/receipt_detail_screen.dart';

class InventoryHistoryScreen extends StatefulWidget {
  const InventoryHistoryScreen({Key? key}) : super(key: key);

  @override
  State<InventoryHistoryScreen> createState() => _InventoryHistoryScreenState();
}

class _InventoryHistoryScreenState extends State<InventoryHistoryScreen> {
  List<StockReceipt> _receipts = [];

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  void _loadReceipts() {
    setState(() {
      _receipts = InventoryService.instance.getReceipts().reversed.toList();
    });
  }

  void _viewDetail(StockReceipt r) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ReceiptDetailScreen(receipt: r)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử Nhập/Xuất'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      backgroundColor: AppTheme.scaffoldBackground,
      body: _receipts.isEmpty
          ? const Center(child: Text('Chưa có giao dịch nào'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _receipts.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final r = _receipts[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: r.receiptType == ReceiptType.export
                        ? AppTheme.warningColor
                        : AppTheme.successColor,
                    child: Icon(
                      r.receiptType == ReceiptType.export
                          ? Icons.outbox
                          : Icons.inventory_2,
                      color: Colors.white,
                    ),
                  ),
                  title: Text('#${r.id} • Sản phẩm ${r.productId}'),
                  subtitle: Text(
                      '${r.importQuantity} × ${r.priceOriginal.toStringAsFixed(0)}đ — ${r.dateEntry.day}/${r.dateEntry.month}/${r.dateEntry.year}'),
                  trailing: Text(
                      r.receiptType == ReceiptType.export ? 'Xuất' : 'Nhập'),
                  onTap: () => _viewDetail(r),
                );
              },
            ),
    );
  }
}
