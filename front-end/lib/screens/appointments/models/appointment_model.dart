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
    );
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
    };
  }
}
