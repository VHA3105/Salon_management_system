import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/catalog/providers/room_provider.dart';
import 'package:management/screens/catalog/models/room_model.dart';
import 'package:management/utils/app_navigator.dart';

class RoomListScreen extends StatelessWidget {
  const RoomListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final roomProvider = Provider.of<RoomProvider>(context);
    final rooms = roomProvider.rooms;

    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách Phòng')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          AppNavigator.toCatalogRoomDetail(context);
        },
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return ListTile(
            title: Text(room.name),
            subtitle: Text('${room.type} • ${room.capacity} người'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                AppNavigator.toCatalogRoomDetail(context, roomId: room.id),
          );
        },
      ),
    );
  }
}
