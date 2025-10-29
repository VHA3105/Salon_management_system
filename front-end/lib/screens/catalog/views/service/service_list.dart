import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:management/screens/catalog/providers/service_provider.dart';
import 'package:management/screens/catalog/views/service/service_form.dart';
import 'package:management/screens/catalog/views/service/service_detail.dart';

class ServiceListScreen extends StatelessWidget {
  const ServiceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceProvider>(context);
    final services = provider.services;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách dịch vụ'),
      ),
      body: services.isEmpty
          ? const Center(child: Text('Chưa có dịch vụ nào'))
          : ListView.builder(
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      service.serviceName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Giá: ${service.price.toStringAsFixed(0)}đ | Buffer: ${service.bufferTime} phút',
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceDetailScreen(service: service),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.edit, color: Colors.blueAccent),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ServiceFormScreen(service: service),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            provider.deleteService(service.serviceId);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Đã xóa dịch vụ "${service.serviceName}"'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
