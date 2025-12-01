import '../appointments/models/appointment_model.dart';

class AppointmentFilter {
  DateTime? selectedDate;
  String? status;
  String? specialist;
  String? service;
  String? room;
  String? customerName;
  TimeRange? timeRange;

  bool get hasActiveFilters {
    return selectedDate != null ||
        status != null ||
        specialist != null ||
        service != null ||
        room != null ||
        customerName != null ||
        timeRange != null;
  }

  void clearAll() {
    selectedDate = null;
    status = null;
    specialist = null;
    service = null;
    room = null;
    customerName = null;
    timeRange = null;
  }

  List<Appointment> applyFilters(List<Appointment> appointments) {
    if (!hasActiveFilters) return appointments;

    return appointments.where((appointment) {
      // Filter by date
      if (selectedDate != null) {
        final appointmentDate = DateTime.parse(appointment.startTime);
        if (!_isSameDay(appointmentDate, selectedDate!)) {
          return false;
        }
      }

      // Filter by status
      if (status != null && appointment.status != status) {
        return false;
      }

      // Filter by specialist (KTV)
      if (specialist != null && appointment.ktvName != specialist) {
        return false;
      }

      // Filter by service
      if (service != null && appointment.serviceName != service) {
        return false;
      }

      // Filter by room
      if (room != null && appointment.resourceId.toString() != room) {
        return false;
      }

      // Filter by customer name
      if (customerName != null &&
          !(appointment.customerName ?? '')
              .toLowerCase()
              .contains(customerName!.toLowerCase())) {
        return false;
      }

      // Filter by time range
      if (timeRange != null) {
        final appointmentTime = DateTime.parse(appointment.startTime);
        final appointmentHour = appointmentTime.hour;

        if (appointmentHour < timeRange!.startHour ||
            appointmentHour >= timeRange!.endHour) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  String toString() {
    final filters = <String>[];
    if (selectedDate != null) {
      filters.add('Ngày: ${selectedDate!.day}/${selectedDate!.month}');
    }
    if (status != null) filters.add('Trạng thái: $status');
    if (specialist != null) filters.add('KTV: $specialist');
    if (service != null) filters.add('Dịch vụ: $service');
    if (room != null) filters.add('Phòng: $room');
    if (customerName != null) filters.add('Khách: $customerName');
    if (timeRange != null) filters.add('Giờ: ${timeRange!.displayText}');

    return filters.isEmpty ? 'Không có bộ lọc' : filters.join(', ');
  }
}

class TimeRange {
  final int startHour;
  final int endHour;
  final String label;

  const TimeRange({
    required this.startHour,
    required this.endHour,
    required this.label,
  });

  String get displayText => '$label ($startHour:00 - ${endHour}:00)';

  static const List<TimeRange> defaultRanges = [
    TimeRange(startHour: 8, endHour: 12, label: 'Sáng'),
    TimeRange(startHour: 12, endHour: 17, label: 'Chiều'),
    TimeRange(startHour: 17, endHour: 21, label: 'Tối'),
    TimeRange(startHour: 21, endHour: 24, label: 'Khuya'),
  ];
}
