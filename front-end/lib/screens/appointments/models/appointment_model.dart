class Appointment {
  final int id;
  final String status;
  final int serviceId;
  final int customerId;
  final int? ktvId;
  final String startTime;
  final String endTime;
  final String? checkInTime;
  final String? checkOutTime;
  final String? notes;

  Appointment({
    required this.id,
    required this.status,
    required this.serviceId,
    required this.customerId,
    this.ktvId,
    required this.startTime,
    required this.endTime,
    this.checkInTime,
    this.checkOutTime,
    this.notes,
  });

  factory Appointment.fromMap(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as int,
      status: json['status'] as String,
      serviceId: (json['serviceId'] ?? json['service']?['id']) as int,
      customerId: (json['customerId'] ?? json['customer']?['id']) as int,
      ktvId: (json['ktvId'] ?? json['ktv']?['id']) as int?,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      checkInTime: json['checkInTime'] as String?,
      checkOutTime: json['checkOutTime'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'status': status,
      'serviceId': serviceId,
      'customerId': customerId,
      'ktvId': ktvId,
      'startTime': startTime,
      'endTime': endTime,
      'checkInTime': checkInTime,
      'checkOutTime': checkOutTime,
      'notes': notes,
    };
  }
}

class CreateAppointmentDto {
  final int serviceId;
  final int customerId;
  final int? ktvId;
  final int? resourceId; // nếu BE cần, thêm field này
  final String startTime; // ISO string
  final String endTime; // ISO string
  final String? notes;

  CreateAppointmentDto({
    required this.serviceId,
    required this.customerId,
    this.ktvId,
    this.resourceId,
    required this.startTime,
    required this.endTime,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'serviceId': serviceId,
        'customerId': customerId,
        'ktvId': ktvId,
        'resourceId': resourceId,
        'startTime': startTime,
        'endTime': endTime,
        'notes': notes,
      };
}
