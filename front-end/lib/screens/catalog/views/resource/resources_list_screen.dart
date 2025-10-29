import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resource_provider.dart';

class ResourcesListScreen extends StatefulWidget {
  const ResourcesListScreen({Key? key}) : super(key: key);

  @override
  State<ResourcesListScreen> createState() => _ResourcesListScreenState();
}

class _ResourcesListScreenState extends State<ResourcesListScreen> {
  String _searchKeyword = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);

    // 🔹 Lấy danh sách phòng (lọc theo type chứa 'phòng')
    final rooms = provider.resources
        .where((r) => r.type.toLowerCase().contains('phòng'))
        .where(
            (r) => r.name.toLowerCase().contains(_searchKeyword.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách phòng')),
      body: Column(
        children: [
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

          // Danh sách phòng
          Expanded(
            child: rooms.isEmpty
                ? const Center(child: Text('Chưa có phòng nào.'))
                : ListView.builder(
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.meeting_room),
                          title: Text(room.name),
                          subtitle: Text('${room.type} • Mã: ${room.code}'),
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
                        ),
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
