class BufferTime {
  final String id;
  final int minutes;
  final String? note;

  BufferTime({
    required this.id,
    required this.minutes,
    this.note,
  });

  // Parse JSON from backend
  factory BufferTime.fromJson(Map<String, dynamic> json) {
    return BufferTime(
      id: json['id'] ?? '',
      minutes: json['minutes'] ?? 0,
      note: json['note'],
    );
  }

  // Convert to JSON for sending to backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'minutes': minutes,
      'note': note,
    };
  }
}
