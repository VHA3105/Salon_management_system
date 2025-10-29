import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:management/screens/catalog/models/resource_model.dart';

class ServiceDetailScreen extends StatelessWidget {
  final Service service;
  const ServiceDetailScreen({Key? key, required this.service})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final resources = service.resources;

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết: ${service.serviceName}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mã dịch vụ: ${service.serviceId}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Giá: ${service.price.toStringAsFixed(0)}đ',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Thời gian chờ: ${service.bufferTime} phút',
                style: const TextStyle(fontSize: 16)),
            const Divider(height: 24),
            const Text(
              'Tài nguyên sử dụng:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (resources.isEmpty) const Text('Chưa có tài nguyên nào.'),
            if (resources.isNotEmpty)
              ...resources.map((r) => ListTile(
                    title: Text(r.name),
                    leading: const Icon(Icons.build),
                  )),
          ],
        ),
      ),
    );
  }
}
