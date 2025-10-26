import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/models/service_model.dart';
import 'package:management/screens/catalog/providers/service_provider.dart';
import 'package:management/screens/catalog/views/service/service_form.dart';
import 'package:management/utils/app_navigator.dart';

class ServiceListScreen extends StatelessWidget {
  const ServiceListScreen({Key? key}) : super(key: key);

  Future<void> _openServiceForm(BuildContext context,
      {Service? service}) async {
    final result = await Navigator.push<Service>(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceFormScreen(existingService: service),
      ),
    );

    if (result != null) {
      final provider = Provider.of<ServiceProvider>(context, listen: false);
      if (service == null) {
        provider.addService(result);
      } else {
        provider.updateService(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceProvider>(context);
    final services = provider.services;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách dịch vụ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Thêm dịch vụ mới',
            onPressed: () => _openServiceForm(context),
          ),
        ],
      ),
      body: services.isEmpty
          ? const Center(child: Text('Chưa có dịch vụ nào'))
          : ListView.separated(
              itemCount: services.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final service = services[index];
                return ListTile(
                  leading:
                      const Icon(Icons.room_service, color: Colors.blueAccent),
                  title: Text(service.name),
                  subtitle: Text(service.description),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openServiceForm(context, service: service);
                      } else if (value == 'delete') {
                        _showDeleteDialog(context, service);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.orange),
                            SizedBox(width: 8),
                            Text('Sửa'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Xóa'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  onTap: () => AppNavigator.toCatalogServiceDetail(
                    context,
                    service: service,
                  ),
                );
              },
            ),
    );
  }

  void _showDeleteDialog(BuildContext context, Service service) {
    final provider = Provider.of<ServiceProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa dịch vụ "${service.name}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteService(service.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
