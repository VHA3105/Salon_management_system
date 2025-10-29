class Room {
  final int id;
  final String name;
  final String type;
  final int capacity;
  final List<int> equipmentIds; // 🧩 Danh sách ID thiết bị

  Room({
    required this.id,
    required this.name,
    required this.type,
    required this.capacity,
    this.equipmentIds = const [],
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      capacity: json['capacity'],
      equipmentIds: List<int>.from(json['equipmentIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'capacity': capacity,
      'equipmentIds': equipmentIds,
    };
  }
}
