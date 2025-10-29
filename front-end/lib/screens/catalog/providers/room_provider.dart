import 'package:flutter/material.dart';
import '../models/room_model.dart';

class RoomProvider with ChangeNotifier {
  final List<Room> _rooms = [
    Room(
        id: 1,
        name: 'Phòng Massage 01',
        type: 'Phòng VIP',
        capacity: 2,
        equipmentIds: [3, 4]),
    Room(
        id: 2,
        name: 'Phòng Massage 02',
        type: 'Phòng Thường',
        capacity: 1,
        equipmentIds: []),
  ];

  List<Room> get rooms => _rooms;

  Room? getById(int id) {
    try {
      return _rooms.firstWhere((room) => room.id == id);
    } catch (e) {
      return null;
    }
  }

  void addRoom(Room room) {
    final newId = _rooms.isNotEmpty ? _rooms.last.id + 1 : 1;
    _rooms.add(Room(
      id: newId,
      name: room.name,
      type: room.type,
      capacity: room.capacity,
      equipmentIds: room.equipmentIds,
    ));
    notifyListeners();
  }

  void updateRoom(Room room) {
    final index = _rooms.indexWhere((r) => r.id == room.id);
    if (index != -1) {
      _rooms[index] = room;
      notifyListeners();
    }
  }

  void deleteRoom(int id) {
    _rooms.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
