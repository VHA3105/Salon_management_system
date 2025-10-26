import 'package:flutter/material.dart';
import 'package:management/screens/catalog/models/room_model.dart';

class RoomProvider extends ChangeNotifier {
  final List<Room> _rooms = [
    Room(
        id: 'r1',
        name: 'Phòng Massage 01',
        type: 'Massage',
        capacity: 2,
        note: 'Có giường đôi'),
    Room(id: 'r2', name: 'Phòng Chăm sóc da 02', type: 'Facial', capacity: 1),
  ];

  List<Room> get rooms => _rooms;

  Room? getById(String id) => _rooms.firstWhere((r) => r.id == id,
      orElse: () => Room(id: '', name: '', type: '', capacity: 0));

  void addRoom(Room room) {
    _rooms.add(room);
    notifyListeners();
  }

  void updateRoom(Room room) {
    final index = _rooms.indexWhere((r) => r.id == room.id);
    if (index != -1) {
      _rooms[index] = room;
      notifyListeners();
    }
  }

  void deleteRoom(String id) {
    _rooms.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
