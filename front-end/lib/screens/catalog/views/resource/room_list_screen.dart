import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resource_provider.dart';

class RoomListScreen extends StatefulWidget {
  const RoomListScreen({Key? key}) : super(key: key);

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  String _searchKeyword = '';
  String _selectedType = 'Tất cả';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);
    final rooms = provider.getRooms();

    // Lọc theo loại
    final filteredRooms = rooms
        .where((r) =>
            (_selectedType == 'Tất cả' ||
                r.name.toLowerCase().contains(_selectedType.toLowerCase())) &&
            r.name.toLowerCase().contains(_searchKeyword.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách phòng')),
      body: Column(
        children: [
          // Bộ lọc loại phòng
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(labelText: 'Loại phòng'),
              items: const [
                DropdownMenuItem(value: 'Tất cả', child: Text('Tất cả')),
                DropdownMenuItem(value: 'VIP', child: Text('Phòng VIP')),
                DropdownMenuItem(value: 'Thường', child: Text('Phòng Thường')),
              ],
              onChanged: (value) => setState(() => _selectedType = value!),
            ),
          ),

          // Ô tìm kiếm
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm kiếm phòng...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchKeyword = value),
            ),
          ),

          // Danh sách
          Expanded(
            child: ListView.builder(
              itemCount: filteredRooms.length,
              itemBuilder: (context, index) {
                final room = filteredRooms[index];
                return ListTile(
                  title: Text('${room.code} – ${room.name}'),
                  subtitle: Text(room.type),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => provider.deleteResource(room.id),
                  ),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/catalog-room-detail',
                      arguments: room.id,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/catalog-room-detail'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
