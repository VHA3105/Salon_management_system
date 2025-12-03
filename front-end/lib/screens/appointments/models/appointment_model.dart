class Appointment {
  final int id;
  String startTime;
  String endTime;
  String checkInTime;
  String checkOutTime;
  final int serviceId;
  final int customerId;
  int ktvId;
  int resourceId;
  String status;
  String? notes;

  String? serviceName;
  double? servicePrice;
  String? customerName;
  String? ktvName;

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
    if (map[parentKey] != null && map[parentKey] is Map<String, dynamic>) {
      return map[parentKey][childKey] as String?;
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

  // ✅ THÊM PHƯƠNG THỨC COPYWITH ĐỂ DỄ DÀNG CẬP NHẬT
  Appointment copyWith({
    int? id,
    int? customerId,
    String? customerName,
    int? serviceId,
    String? serviceName,
    double? servicePrice,
    int? ktvId,
    String? ktvName,
    int? resourceId,
    String? startTime,
    String? endTime,
    String? status,
    String? notes,
    String? checkInTime,
    String? checkOutTime,
  }) {
    return Appointment(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      servicePrice: servicePrice ?? this.servicePrice,
      ktvId: ktvId ?? this.ktvId,
      ktvName: ktvName ?? this.ktvName,
      resourceId: resourceId ?? this.resourceId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
    );
  }

  @override
  String toString() {
    return 'Appointment(id: $id, customer: $customerName, service: $serviceName, status: $status)';
  }
}

class CreateAppointmentDto {
  final String startTime;
  final String? endTime;
  final String? checkInTime;
  final String? checkOutTime;
  final int serviceId;
  final int customerId;
  final int? ktvId;
  final int? resourceId;
  final String? notes;

  CreateAppointmentDto({
    required this.startTime,
    this.endTime,
    this.checkInTime,
    this.checkOutTime,
    required this.serviceId,
    required this.customerId,
    this.ktvId,
    this.resourceId,
    this.notes,
  }) {
    _validateTimeConstraints();
  }

  void _validateTimeConstraints() {
    final start = DateTime.parse(startTime);

    if (start.isBefore(DateTime.now().subtract(const Duration(minutes: 1)))) {
      throw ArgumentError('Thời gian bắt đầu không thể ở quá khứ');
    }

    if (endTime != null && endTime!.isNotEmpty) {
      final end = DateTime.parse(endTime!);
      final duration = end.difference(start);

      if (duration.inMinutes < 30) {
        throw ArgumentError(
            'Thời gian kết thúc phải sau ít nhất 30 phút so với thời gian bắt đầu');
      }

      if (end.isBefore(start)) {
        throw ArgumentError(
            'Thời gian kết thúc không thể trước thời gian bắt đầu');
      }
    }
  }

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
      if (notes != null) 'notes': notes,
    };
  }

  // Factory method để tạo từ Map (nếu cần)
  factory CreateAppointmentDto.fromMap(Map<String, dynamic> map) {
    return CreateAppointmentDto(
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String?,
      checkInTime: map['checkInTime'] as String?,
      checkOutTime: map['checkOutTime'] as String?,
      serviceId: map['serviceId'] as int,
      customerId: map['customerId'] as int,
      ktvId: map['ktvId'] as int?,
      resourceId: map['resourceId'] as int?,
      notes: map['notes'] as String?,
    );
  }

  @override
  String toString() {
    return 'CreateAppointmentDto(serviceId: $serviceId, customerId: $customerId, startTime: $startTime)';
  }
}
