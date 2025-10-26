import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/price_model.dart';
import 'package:management/screens/catalog/providers/price_provider.dart';
import 'package:management/screens/catalog/views/price/price_detail.dart';
import 'package:management/utils/app_theme.dart';

class PriceListScreen extends StatelessWidget {
  const PriceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final priceProvider = Provider.of<PriceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách bảng giá'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PriceDetailScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: priceProvider.prices.isEmpty
          ? const Center(child: Text('Chưa có dữ liệu bảng giá'))
          : ListView.builder(
              itemCount: priceProvider.prices.length,
              itemBuilder: (context, index) {
                final price = priceProvider.prices[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      price.name,
                      style: AppTheme.headlineSmall,
                    ),
                    subtitle: Text(
                      '${price.amount.toStringAsFixed(0)} ${price.currency}',
                      style: AppTheme.bodySmall,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PriceDetailScreen(priceId: price.id),
                        ),
                      );
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          _confirmDelete(context, priceProvider, price),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _confirmDelete(
      BuildContext context, PriceProvider provider, Price price) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa bảng giá "${price.name}" không?'),
        actions: [
          TextButton(
            child: const Text('Hủy'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Xóa'),
            onPressed: () {
              provider.deletePrice(price.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
