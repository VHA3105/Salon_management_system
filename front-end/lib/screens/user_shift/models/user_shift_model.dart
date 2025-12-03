class UserShift {
  final int? id;
  final int userId;
  final int shiftId;
  final DateTime dayApply;

  // Các field phụ để hiển thị
  final String? userName;
  final String? shiftName;
  final String? startTime;
  final String? endTime;

  UserShift({
    this.id,
    required this.userId,
    required this.shiftId,
    required this.dayApply,
    this.userName,
    this.shiftName,
    this.startTime,
    this.endTime,
  });

  factory UserShift.fromJson(Map<String, dynamic> json) {
    return UserShift(
      id: json['id'],
      userId: json['userId'],
      shiftId: json['shiftId'],
      dayApply: DateTime.parse(json['dayApply']),
      userName: json['user'] != null ? json['user']['name'] : null,
      shiftName: json['shift'] != null ? json['shift']['name'] : null,
      startTime: json['shift'] != null ? json['shift']['startTime'] : null,
      endTime: json['shift'] != null ? json['shift']['endTime'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'shiftId': shiftId,
      'dayApply': dayApply.toIso8601String(),
    };
  }
}
