class Shift {
  final int? id;
  final String name;
  final String startTime; // Lưu dưới dạng chuỗi ISO để dễ xử lý
  final String endTime;
  final int breakMinutes;
  final bool isOvertime;

  Shift({
    this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.breakMinutes = 0,
    this.isOvertime = false,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'],
      name: json['name'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      breakMinutes: json['breakMinutes'] ?? 0,
      isOvertime: json['isOvertime'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'startTime': startTime,
      'endTime': endTime,
      'breakMinutes': breakMinutes,
      'isOvertime': isOvertime,
    };
  }
}
