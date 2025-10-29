import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/resource_provider.dart';
import 'package:management/screens/catalog/models/resource_model.dart';
import 'resource_detail_screen.dart';
import 'package:management/screens/catalog/views/resource/resource_detail_screen.dart';

class RoomListScreen extends StatelessWidget {
  const RoomListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResourceProvider>(context);
    final rooms = provider.resources.where((r) => r.type == 'Phòng').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách Phòng'),
      ),
      body: rooms.isEmpty
          ? const Center(child: Text('Chưa có phòng nào'))
          : ListView.separated(
              itemCount: rooms.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final room = rooms[index];
                return ListTile(
                  leading: const Icon(Icons.meeting_room),
                  title: Text(room.name),
                  subtitle: Text('Loại: ${room.type}'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ResourceDetailScreen(resourceId: room.id),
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
