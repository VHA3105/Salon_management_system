import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/service_provider.dart';
import 'package:management/screens/catalog/models/service_model.dart';

class ServiceListScreen extends StatelessWidget {
  const ServiceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục Dịch vụ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/service-detail');
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: provider.services.length,
        itemBuilder: (context, index) {
          final service = provider.services[index];
          return ListTile(
            title: Text(service.name),
            subtitle: Text(service.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    Navigator.pushNamed(context, '/service-detail',
                        arguments: service);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    provider.delete(service.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
