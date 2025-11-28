class CreateAppointmentDto {
  final String startTime;
  final String? endTime;
  final String? checkInTime;
  final String? checkOutTime;
  final int serviceId;
  final int customerId;
  final int? ktvId;
  final int? resourceId;

  CreateAppointmentDto({
    required this.startTime,
    this.endTime,
    this.checkInTime,
    this.checkOutTime,
    required this.serviceId,
    required this.customerId,
    this.ktvId,
    this.resourceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'startTime': startTime,
      if (endTime != null) 'endTime': endTime,
      if (checkInTime != null) 'checkInTime': checkInTime,
      if (checkOutTime != null) 'checkOutTime': checkOutTime,
      'serviceId': serviceId,
      'customerId': customerId,
      if (ktvId != null) 'ktvId': ktvId,
      if (resourceId != null) 'resourceId': resourceId,
    };
  }
}

class Appointment {
  final int id;
  final String startTime;
  String endTime;
  String checkInTime;
  String checkOutTime;
  final int serviceId;
  final int customerId;
  final int ktvId;
  final int resourceId;
  String status;
  String? notes;

  // THÊM CÁC FIELD MỚI ĐỂ MATCH BACKEND
  final String? serviceName;
  final double? servicePrice;
  final String? customerName;
  final String? ktvName;

  Appointment({
    required this.id,
    required this.startTime,
    this.endTime = '',
    this.checkInTime = '',
    this.checkOutTime = '',
    required this.serviceId,
    required this.customerId,
    required this.ktvId,
    required this.resourceId,
    required this.status,
    this.notes,
    // THÊM CÁC FIELD MỚI
    this.serviceName,
    this.servicePrice,
    this.customerName,
    this.ktvName,
  });

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'] as int,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String? ?? '',
      checkInTime: map['checkInTime'] as String? ?? '',
      checkOutTime: map['checkOutTime'] as String? ?? '',
      serviceId: map['serviceId'] as int,
      customerId: map['customerId'] as int,
      ktvId: map['ktvId'] as int? ?? 0,
      resourceId: map['resourceId'] as int? ?? 0,
      status: map['status'] as String? ?? 'pending',
      notes: map['notes'] as String?,
      // XỬ LÝ CÁC FIELD NESTED TỪ BACKEND
      serviceName: _getNestedString(map, 'service', 'name'),
      servicePrice: _getNestedDouble(map, 'service', 'price'),
      customerName: _getNestedString(map, 'customer', 'name'),
      ktvName: _getNestedString(map, 'ktv', 'name'),
    );
  }

  // HELPER METHODS ĐỂ XỬ LÝ NESTED OBJECTS
  static String? _getNestedString(
      Map<String, dynamic> map, String parentKey, String childKey) {
    // ✅ THÊM DEBUG ĐỂ KIỂM TRA
    print('🟡 Looking for $parentKey.$childKey in map: ${map.keys}');

    if (map[parentKey] != null && map[parentKey] is Map<String, dynamic>) {
      final result = map[parentKey][childKey] as String?;
      print('🟡 Found $parentKey.$childKey: $result');
      return result;
    } else {
      print('🔴 $parentKey.$childKey not found or not a Map');
    }
    return null;
  }

  static double? _getNestedDouble(
      Map<String, dynamic> map, String parentKey, String childKey) {
    if (map[parentKey] != null && map[parentKey] is Map) {
      final value = map[parentKey][childKey];
      if (value != null) {
        return value is double ? value : double.tryParse(value.toString());
      }
    }
    return null;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime,
      'endTime': endTime,
      'checkInTime': checkInTime,
      'checkOutTime': checkOutTime,
      'serviceId': serviceId,
      'customerId': customerId,
      'ktvId': ktvId,
      'resourceId': resourceId,
      'status': status,
      'notes': notes,
      'serviceName': serviceName,
      'servicePrice': servicePrice,
      'customerName': customerName,
      'ktvName': ktvName,
    };
  }

  @override
  String toString() {
    return 'Appointment(id: $id, customer: $customerName, service: $serviceName, status: $status)';
  }
}
