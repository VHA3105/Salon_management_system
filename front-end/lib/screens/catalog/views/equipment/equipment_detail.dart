import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/equipment_provider.dart';

class EquipmentDetailScreen extends StatelessWidget {
  const EquipmentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final equipmentId = ModalRoute.of(context)?.settings.arguments as String?;
    final provider = Provider.of<EquipmentProvider>(context, listen: false);
    final equipment = provider.getEquipmentById(equipmentId!);

    if (equipment == null) {
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy thiết bị')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(equipment.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mã thiết bị: ${equipment.code}',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Mô tả: ${equipment.description ?? "Không có"}'),
            const SizedBox(height: 8),
            Text('Tình trạng: ${equipment.status ?? "Không xác định"}'),
          ],
        ),
      ),
    );
  }
}
