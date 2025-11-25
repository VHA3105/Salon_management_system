import '../bookings/customer_model.dart';
import '../bookings/service_model.dart';
import '../bookings/ktv_model.dart';

class Appointment {
  final int id;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status;
  final ServiceModel service;
  final CustomerModel customer;
  final KtvModel? ktv;
  final int? resourceId;

  Appointment({
    required this.id,
    required this.startTime,
    this.endTime,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    required this.service,
    required this.customer,
    this.ktv,
    this.resourceId,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      checkInTime: json['checkInTime'] != null
          ? DateTime.parse(json['checkInTime'])
          : null,
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.parse(json['checkOutTime'])
          : null,
      status: json['status'],
      service: ServiceModel.fromJson(json['service']),
      customer: CustomerModel.fromJson(json['customer']),
      ktv: json['ktv'] != null ? KtvModel.fromJson(json['ktv']) : null,
      resourceId: json['resourceId'],
    );
  }
}
