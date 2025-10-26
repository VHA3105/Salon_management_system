class Room {
  final String id;
  final String name;
  final String type;
  final int capacity;
  final String? note;
  final String? description; // ✅ thêm
  bool isAvailable;

  Room({
    required this.id,
    required this.name,
    required this.type,
    required this.capacity,
    this.note,
    this.description, // ✅ thêm
    this.isAvailable = true,
  });
}
