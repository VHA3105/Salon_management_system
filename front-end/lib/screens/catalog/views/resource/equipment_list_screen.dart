import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'resource_detail_screen.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);
    final equipments =
        provider.resources.where((r) => r.type == 'Thiết bị').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách Thiết bị'),
      ),
      body: equipments.isEmpty
          ? const Center(child: Text('Chưa có thiết bị nào'))
          : ListView.separated(
              itemCount: equipments.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final eq = equipments[index];
                return ListTile(
                  leading: const Icon(Icons.build_circle_outlined),
                  title: Text(eq.name),
                  subtitle: Text('Loại: ${eq.type}'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResourceDetailScreen(resourceId: eq.id),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ResourceDetailScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
