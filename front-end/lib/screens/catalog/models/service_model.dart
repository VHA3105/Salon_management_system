import 'resource_model.dart';

class Service {
  final int id;
  final String name;
  final double price;
  final int bufferTime;
  final List<Resource> resources; // danh sách tài nguyên sử dụng

  Service({
    required this.id,
    required this.name,
    required this.price,
    required this.bufferTime,
    this.resources = const [],
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['Service_ID'],
      name: json['Service_Name'],
      price: (json['Price'] as num).toDouble(),
      bufferTime: json['BufferTime'],
      resources: (json['Resources'] as List<dynamic>?)
              ?.map((e) => Resource.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Service_ID': id,
      'Service_Name': name,
      'Price': price,
      'BufferTime': bufferTime,
      'Resources': resources.map((r) => r.toJson()).toList(),
    };
  }
}
