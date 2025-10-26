import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/equipment_provider.dart';
import 'equipment_form_screen.dart';

class EquipmentListScreen extends StatelessWidget {
  const EquipmentListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final equipmentProvider = Provider.of<EquipmentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách thiết bị'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EquipmentFormScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: equipmentProvider.equipments.length,
        itemBuilder: (context, index) {
          final eq = equipmentProvider.equipments[index];
          return ListTile(
            title: Text(eq.name),
            subtitle: Text('${eq.type} - ${eq.status}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EquipmentFormScreen(equipment: eq),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Xóa thiết bị'),
                        content:
                            Text('Bạn có chắc muốn xóa "${eq.name}" không?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () {
                              equipmentProvider.deleteEquipment(eq.id);
                              Navigator.pop(context);
                            },
                            child: const Text('Xóa'),
                          ),
                        ],
                      ),
                    );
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
