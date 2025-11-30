import 'package:management/screens/resource/models/resource_model.dart';

class Service {
  final int id;
  final String name;
  final double price;
  final int bufferTime;
  final List<Resource> rooms; // phòng được chọn
  final List<String> usedItems; // tài nguyên tiêu hao (tinh dầu, mặt nạ,...)

  Service({
    required this.id,
    required this.name,
    required this.price,
    required this.bufferTime,
    required this.rooms,
    required this.usedItems,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['Service_ID'],
      name: json['Service_Name'],
      price: (json['Price'] as num).toDouble(),
      bufferTime: json['BufferTime'],
      rooms: (json['Rooms'] as List<dynamic>? ?? [])
          .map((r) => Resource.fromJson(r))
          .toList(),
      usedItems: List<String>.from(json['UsedItems'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Service_ID': id,
      'Service_Name': name,
      'Price': price,
      'BufferTime': bufferTime,
      'Rooms': rooms.map((r) => r.toJson()).toList(),
      'UsedItems': usedItems,
    };
  }
}
