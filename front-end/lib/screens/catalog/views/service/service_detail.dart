import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final service = ModalRoute.of(context)!.settings.arguments as Service?;

    if (service == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thông tin dịch vụ')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(service.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tên dịch vụ: ${service.name}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Mô tả: ${service.description}'),
            const SizedBox(height: 8),
            Text('Giá: ${service.price.toStringAsFixed(0)} đ',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}
