import 'package:flutter/material.dart';

// Thêm vào file shift_model.dart
class Employee {
  final int id;
  final String name;
  final String role;
  final String avatar;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.avatar,
  });
}

class ShiftAssignment {
  final int id;
  final Shift shift;
  final Employee employee;
  final DateTime date;
  final TimeOfDay? checkIn;
  final TimeOfDay? checkOut;
  final String status; // 'scheduled', 'checked_in', 'completed', 'absent'

  ShiftAssignment({
    required this.id,
    required this.shift,
    required this.employee,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.status = 'scheduled',
  });

  // Copy with để tạo bản sao với các thuộc tính mới
  ShiftAssignment copyWith({
    int? id,
    Shift? shift,
    Employee? employee,
    DateTime? date,
    TimeOfDay? checkIn,
    TimeOfDay? checkOut,
    String? status,
  }) {
    return ShiftAssignment(
      id: id ?? this.id,
      shift: shift ?? this.shift,
      employee: employee ?? this.employee,
      date: date ?? this.date,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      status: status ?? this.status,
    );
  }

  // Tạo dữ liệu mẫu
  static List<Employee> get sampleEmployees {
    return [
      Employee(
        id: 1,
        name: 'Nguyễn Văn A',
        role: 'Thợ tóc',
        avatar: 'https://ui-avatars.com/api/?name=Nguyen+Van+A',
      ),
      Employee(
        id: 2,
        name: 'Trần Thị B',
        role: 'Nail Artist',
        avatar: 'https://ui-avatars.com/api/?name=Tran+Thi+B',
      ),
      Employee(
        id: 3,
        name: 'Lê Văn C',
        role: 'Spa Therapist',
        avatar: 'https://ui-avatars.com/api/?name=Le+Van+C',
      ),
      Employee(
        id: 4,
        name: 'Phạm Thị D',
        role: 'Thợ tóc',
        avatar: 'https://ui-avatars.com/api/?name=Pham+Thi+D',
      ),
      Employee(
        id: 5,
        name: 'Hoàng Văn E',
        role: 'Nail Artist',
        avatar: 'https://ui-avatars.com/api/?name=Hoang+Van+E',
      ),
    ];
  }
}

class Shift {
  final int? id;
  final String name;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final int breakMinutes;
  final bool isOvertime;
  final Color? color;

  Shift({
    this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.breakMinutes = 0,
    this.isOvertime = false,
    this.color,
  });

  // Tính tổng thời gian làm việc (giờ)
  double get totalHours {
    final startHour = startTime.hour + startTime.minute / 60;
    final endHour = endTime.hour + endTime.minute / 60;
    final workHours = endHour - startHour - (breakMinutes / 60);
    return workHours > 0 ? workHours : 0;
  }

  // Chuyển TimeOfDay thành string hiển thị
  String getStartTimeString(BuildContext context) {
    return startTime.format(context);
  }

  String getEndTimeString(BuildContext context) {
    return endTime.format(context);
  }

  // Copy với các thuộc tính mới
  Shift copyWith({
    int? id,
    String? name,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    int? breakMinutes,
    bool? isOvertime,
    Color? color,
  }) {
    return Shift(
      id: id ?? this.id,
      name: name ?? this.name,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      isOvertime: isOvertime ?? this.isOvertime,
      color: color ?? this.color,
    );
  }

  // Tạo dữ liệu mẫu
  static List<Shift> get sampleShifts {
    return [
      Shift(
        id: 1,
        name: 'Ca Sáng',
        startTime: const TimeOfDay(hour: 8, minute: 0),
        endTime: const TimeOfDay(hour: 12, minute: 0),
        breakMinutes: 0,
        isOvertime: false,
        color: Colors.blue,
      ),
      Shift(
        id: 2,
        name: 'Ca Chiều',
        startTime: const TimeOfDay(hour: 13, minute: 0),
        endTime: const TimeOfDay(hour: 17, minute: 0),
        breakMinutes: 30,
        isOvertime: false,
        color: Colors.green,
      ),
      Shift(
        id: 3,
        name: 'Ca Tối',
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 22, minute: 0),
        breakMinutes: 30,
        isOvertime: false,
        color: Colors.purple,
      ),
      Shift(
        id: 4,
        name: 'Ca Tăng Ca 1',
        startTime: const TimeOfDay(hour: 22, minute: 0),
        endTime: const TimeOfDay(hour: 1, minute: 0),
        breakMinutes: 15,
        isOvertime: true,
        color: Colors.orange,
      ),
      Shift(
        id: 5,
        name: 'Ca Cuối Tuần',
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 18, minute: 0),
        breakMinutes: 60,
        isOvertime: true,
        color: Colors.red,
      ),
    ];
  }
}

// Helper extension để format TimeOfDay
extension TimeOfDayExtension on TimeOfDay {
  String format(BuildContext context) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, minute);
    return TimeOfDay.fromDateTime(dt).format(context);
  }

  String to24Hour() {
    final hourString = hour.toString().padLeft(2, '0');
    final minuteString = minute.toString().padLeft(2, '0');
    return '$hourString:$minuteString';
  }
}
