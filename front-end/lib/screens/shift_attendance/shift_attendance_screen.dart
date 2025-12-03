import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'shift_attendance_service.dart';
import 'shift_model.dart';

class ShiftAttendanceScreen extends StatefulWidget {
  static const routeName = '/shift-attendance';

  const ShiftAttendanceScreen({Key? key}) : super(key: key);

  @override
  State<ShiftAttendanceScreen> createState() => _ShiftAttendanceScreenState();
}

class _ShiftAttendanceScreenState extends State<ShiftAttendanceScreen> {
  final ShiftAttendanceService _service = ShiftAttendanceService.instance;
  ShiftModel? _selectedShift;
  bool _isLoading = false;
  String? _lastMessage;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() => _isLoading = true);
    await _service.initFromPrefs();
    final current = await _service.getCurrentShift();
    setState(() {
      _selectedShift = current ??
          (_service.availableShifts.isNotEmpty
              ? _service.availableShifts.first
              : null);
      _isLoading = false;
    });
  }

  Future<void> _handleCheckIn() async {
    if (_selectedShift == null) return;
    setState(() => _isLoading = true);
    final res = await _service.checkIn(_selectedShift!.id);
    setState(() {
      _lastMessage = res;
      _isLoading = false;
    });
  }

  Future<void> _handleCheckOut() async {
    if (_selectedShift == null) return;
    setState(() => _isLoading = true);
    final res = await _service.checkOut(_selectedShift!.id);
    setState(() {
      _lastMessage = res;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusText =
        _service.isCheckedIn ? 'Đang trong ca' : 'Chưa điểm danh';
    final lastTs = _service.lastTimestamp;
    final lastText = lastTs != null ? 'Lần cuối: ${lastTs.toLocal()}' : null;

    return Scaffold(
      backgroundColor: AppTheme.spaBackground,
      appBar: AppBar(
        title: const Text('Điểm danh'),
        backgroundColor: AppTheme.spaPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(statusText,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                          if (lastText != null)
                            Text(lastText,
                                style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      ElevatedButton.icon(
                        icon: Icon(_service.isCheckedIn
                            ? Icons.logout
                            : Icons.how_to_reg),
                        label: Text(
                            _service.isCheckedIn ? 'Kết thúc ca' : 'Vào ca'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.spaPrimary,
                            foregroundColor: Colors.white),
                        onPressed: () async {
                          // show confirmation dialog
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Xác nhận'),
                              content: Text(_service.isCheckedIn
                                  ? 'Bạn có chắc muốn kết thúc ca không?'
                                  : 'Bạn có chắc muốn vào ca không?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(false),
                                    child: const Text('Hủy')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.of(ctx).pop(true),
                                    child: const Text('Xác nhận')),
                              ],
                            ),
                          );
                          if (confirmed != true) return;

                          if (!mounted) return;
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.showSnackBar(
                              const SnackBar(content: Text('Đang xử lý...')));
                          final result = await _service
                              .toggleAttendance(_selectedShift?.id ?? '');
                          if (!mounted) return;
                          messenger.hideCurrentSnackBar();
                          messenger
                              .showSnackBar(SnackBar(content: Text(result)));
                          if (!mounted) return;
                          setState(() {});
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Shift selector (styled for spa)
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.spaBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Chọn ca',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          DropdownButton<ShiftModel>(
                            isExpanded: true,
                            value: _selectedShift,
                            hint: const Text('Chọn ca làm việc'),
                            items: _service.availableShifts
                                .map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                        '${s.name} (${_formatShiftTime(s)})')))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedShift = v),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Actions (kept for explicit buttons if user wants separate)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.how_to_reg),
                          label: const Text('Vào ca'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.spaAccent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: Colors.white),
                          onPressed:
                              _selectedShift == null ? null : _handleCheckIn,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.logout),
                          label: const Text('Kết thúc ca'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.spaPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: Colors.white),
                          onPressed:
                              _selectedShift == null ? null : _handleCheckOut,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  if (_lastMessage != null)
                    Card(
                      color: AppTheme.spaPrimary.withAlpha(20),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(_lastMessage!,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),

                  const Spacer(),
                  Text('Ghi chú:',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                  const SizedBox(height: 4),
                  const Text(
                      '- Giao diện mẫu, bạn có thể kết nối API thực sau.'),
                ],
              ),
      ),
    );
  }

  String _formatShiftTime(ShiftModel s) {
    final start = TimeOfDay.fromDateTime(s.start);
    final end = TimeOfDay.fromDateTime(s.end);
    return '${_two(start.hour)}:${_two(start.minute)} - ${_two(end.hour)}:${_two(end.minute)}';
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}
