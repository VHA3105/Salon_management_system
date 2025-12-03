import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'shift_attendance_service.dart';

/// A compact widget with quick access Điểm danh icon.
/// Usage: place in an AppBar `actions: [QuickShiftActions()]` or anywhere quick access is needed.
class QuickShiftActions extends StatelessWidget {
  final ShiftAttendanceService? service;
  const QuickShiftActions({Key? key, this.service}) : super(key: key);

  ShiftAttendanceService get _service =>
      service ?? ShiftAttendanceService.instance;

  @override
  Widget build(BuildContext context) {
    const primary = AppTheme.spaPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Điểm danh',
          icon: const Icon(Icons.how_to_reg, color: primary),
          onPressed: () => _confirmAndToggle(context),
        ),
      ],
    );
  }

  Future<void> _confirmAndToggle(BuildContext context) async {
    final isCheckedIn = _service.isCheckedIn;
    final actionLabel = isCheckedIn ? 'Kết thúc ca' : 'Vào ca';
    // Capture the messenger synchronously (before any async gap) so we
    // don't use the BuildContext across async gaps (avoids analyzer warnings).
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Bạn có chắc muốn $actionLabel không?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Xác nhận')),
        ],
      ),
    );

    if (confirmed != true) return;

    messenger.showSnackBar(const SnackBar(content: Text('Đang xử lý...')));
    final result = await _service.toggleAttendance('');
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(result)));
  }
}
