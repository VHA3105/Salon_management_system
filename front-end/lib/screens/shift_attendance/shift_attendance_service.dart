import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'shift_model.dart';

class ShiftAttendanceService {
  ShiftAttendanceService._private();
  static final ShiftAttendanceService instance =
      ShiftAttendanceService._private();
  final List<ShiftModel> availableShifts = [
    ShiftModel(
        id: '1',
        name: 'Morning',
        start: DateTime(2025, 1, 1, 8),
        end: DateTime(2025, 1, 1, 12)),
    ShiftModel(
        id: '2',
        name: 'Afternoon',
        start: DateTime(2025, 1, 1, 12),
        end: DateTime(2025, 1, 1, 17)),
    ShiftModel(
        id: '3',
        name: 'Evening',
        start: DateTime(2025, 1, 1, 17),
        end: DateTime(2025, 1, 1, 21)),
  ];

  bool _isCheckedIn = false;
  DateTime? _lastTimestamp;

  // Preferences keys
  static const _kIsCheckedIn = 'shift_attendance_is_checked_in';
  static const _kLastTimestamp = 'shift_attendance_last_timestamp';

  /// Initialize state from SharedPreferences. Call once at app startup if needed.
  Future<void> initFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isCheckedIn = prefs.getBool(_kIsCheckedIn) ?? false;
    final ts = prefs.getInt(_kLastTimestamp);
    if (ts != null) _lastTimestamp = DateTime.fromMillisecondsSinceEpoch(ts);
  }

  /// Returns whether the mock user is currently checked in.
  bool get isCheckedIn => _isCheckedIn;

  /// Returns last check-in/out timestamp (may be null).
  DateTime? get lastTimestamp => _lastTimestamp;

  // Simulate retrieving the currently-preferred/default shift for the logged in employee.
  Future<ShiftModel?> getCurrentShift() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return availableShifts.first;
  }

  // Simulate check-in action. Returns a human-readable timestamp message.
  Future<String> checkIn(String shiftId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final now = DateTime.now();
    _isCheckedIn = true;
    _lastTimestamp = now;
    // persist
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsCheckedIn, _isCheckedIn);
    await prefs.setInt(_kLastTimestamp, now.millisecondsSinceEpoch);
    return 'Đã điểm danh vào lúc ${now.toLocal()}';
  }

  // Simulate check-out action.
  Future<String> checkOut(String shiftId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final now = DateTime.now();
    _isCheckedIn = false;
    _lastTimestamp = now;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsCheckedIn, _isCheckedIn);
    await prefs.setInt(_kLastTimestamp, now.millisecondsSinceEpoch);
    return 'Đã kết thúc ca lúc ${now.toLocal()}';
  }

  /// Toggle attendance: if currently checked-in, check-out; otherwise check-in.
  Future<String> toggleAttendance(String shiftId) async {
    if (_isCheckedIn) {
      return await checkOut(shiftId);
    } else {
      return await checkIn(shiftId);
    }
  }
}
