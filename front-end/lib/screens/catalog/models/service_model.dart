import 'package:flutter/foundation.dart';
import 'resource_model.dart';

class Service {
  final int serviceId; // tương ứng Service_ID trong SQL
  String serviceName;
  double price;
  int bufferTime;
  List<Resource> resources;

  Service({
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.bufferTime,
    this.resources = const [],
  });

  // ✅ Factory: Chuyển từ JSON (nếu bạn fetch từ API)
  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['Service_ID'] ?? 0,
      serviceName: json['Service_Name'] ?? '',
      price: (json['Price'] ?? 0).toDouble(),
      bufferTime: json['BufferTime'] ?? 0,
      resources: (json['Resources'] as List<dynamic>?)
              ?.map((r) => Resource.fromJson(r))
              .toList() ??
          [],
    );
  }

  // ✅ Chuyển ngược lại thành JSON (nếu bạn muốn gửi lên server)
  Map<String, dynamic> toJson() {
    return {
      'Service_ID': serviceId,
      'Service_Name': serviceName,
      'Price': price,
      'BufferTime': bufferTime,
      'Resources': resources.map((r) => r.toJson()).toList(),
    };
  }

  // ✅ Thêm hàm copyWith() để sửa lỗi provider
  Service copyWith({
    int? serviceId,
    String? serviceName,
    double? price,
    int? bufferTime,
    List<Resource>? resources,
  }) {
    return Service(
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      price: price ?? this.price,
      bufferTime: bufferTime ?? this.bufferTime,
      resources: resources ?? this.resources,
    );
  }
}
