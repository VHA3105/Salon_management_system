import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resource_provider.dart';

class EquipmentListScreen extends StatefulWidget {
  const EquipmentListScreen({Key? key}) : super(key: key);

  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  String _searchKeyword = '';
  String _filterCategory = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);
    final equipments = provider.getEquipments();

    final filteredEquipments = equipments
        .where((r) =>
            (_filterCategory == 'Tất cả' ||
                r.name.toLowerCase().contains(_filterCategory.toLowerCase())) &&
            r.name.toLowerCase().contains(_searchKeyword.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách thiết bị')),
      body: Column(
        children: [
          // Bộ lọc nhóm thiết bị
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: _filterCategory,
              decoration: const InputDecoration(labelText: 'Nhóm thiết bị'),
              items: const [
                DropdownMenuItem(value: 'Tất cả', child: Text('Tất cả')),
                DropdownMenuItem(value: 'Máy', child: Text('Máy')),
                DropdownMenuItem(value: 'Giường', child: Text('Giường')),
              ],
              onChanged: (value) => setState(() => _filterCategory = value!),
            ),
          ),

          // Ô tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm kiếm thiết bị...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchKeyword = value),
            ),
          ),

          // Danh sách thiết bị
          Expanded(
            child: ListView.builder(
              itemCount: filteredEquipments.length,
              itemBuilder: (context, index) {
                final equipment = filteredEquipments[index];
                return ListTile(
                  title: Text('${equipment.code} – ${equipment.name}'),
                  subtitle: Text(equipment.type),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => provider.deleteResource(equipment.id),
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/catalog-resource-detail',
                    arguments: equipment.id.toString(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, '/catalog-resource-detail'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
