import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/service_provider.dart';
import '../../models/service_model.dart';

class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({Key? key}) : super(key: key);

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  String _searchKeyword = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ServiceProvider>(context);
    final services = provider.services
        .where(
            (s) => s.name.toLowerCase().contains(_searchKeyword.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách dịch vụ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm kiếm dịch vụ...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchKeyword = value),
            ),
          ),
          Expanded(
            child: services.isEmpty
                ? const Center(child: Text('Chưa có dịch vụ nào.'))
                : ListView.builder(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final s = services[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.design_services),
                          title: Text(s.name),
                          subtitle: Text(
                              'Giá: ${s.price.toStringAsFixed(0)} VNĐ • Buffer: ${s.bufferTime}p'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => provider.deleteService(s.id),
                          ),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/catalog-service-detail',
                              arguments: s,
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, '/catalog-service-detail'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
