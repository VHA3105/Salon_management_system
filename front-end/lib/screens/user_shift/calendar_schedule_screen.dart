import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';
import './models/user_shift_model.dart';

enum ViewMode { day, week, month }

class CalendarScheduleScreen extends StatefulWidget {
  final int? userId;

  const CalendarScheduleScreen({Key? key, this.userId}) : super(key: key);

  @override
  State<CalendarScheduleScreen> createState() => _CalendarScheduleScreenState();
}

class _CalendarScheduleScreenState extends State<CalendarScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List<UserShift>> _groupedEvents = {};
  bool _isLoading = true;
  String? _errorMessage;
  ViewMode _viewMode = ViewMode.day;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() => _isLoading = true);
    try {
      final shifts = _getMockShifts();
      final grouped = <DateTime, List<UserShift>>{};
      for (var s in shifts) {
        final key = DateTime(s.dayApply.year, s.dayApply.month, s.dayApply.day);
        grouped.putIfAbsent(key, () => []).add(s);
      }
      setState(() {
        _groupedEvents = grouped;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Lỗi tải lịch làm việc: $e';
      });
    }
  }

  List<UserShift> _getMockShifts() {
    final now = DateTime.now();
    return [
      UserShift(
        id: 1,
        userId: 1,
        shiftId: 1,
        dayApply: now,
        userName: 'Annette Black',
        shiftName: 'Ca sáng',
        startTime: '2025-12-04T08:00:00Z',
        endTime: '2025-12-04T12:00:00Z',
      ),
      UserShift(
        id: 2,
        userId: 1,
        shiftId: 2,
        dayApply: now,
        userName: 'Annette Black',
        shiftName: 'Ca chiều',
        startTime: '2025-12-04T13:00:00Z',
        endTime: '2025-12-04T17:00:00Z',
      ),
      UserShift(
        id: 3,
        userId: 1,
        shiftId: 1,
        dayApply: now.add(const Duration(days: 1)),
        userName: 'Annette Black',
        shiftName: 'Ca sáng',
        startTime: '2025-12-05T08:00:00Z',
        endTime: '2025-12-05T12:00:00Z',
      ),
      UserShift(
        id: 4,
        userId: 1,
        shiftId: 2,
        dayApply: now.add(const Duration(days: 2)),
        userName: 'Annette Black',
        shiftName: 'Ca chiều',
        startTime: '2025-12-06T13:00:00Z',
        endTime: '2025-12-06T17:00:00Z',
      ),
      UserShift(
        id: 5,
        userId: 1,
        shiftId: 3,
        dayApply: now.add(const Duration(days: 2)),
        userName: 'Annette Black',
        shiftName: 'Ca tối',
        startTime: '2025-12-06T18:00:00Z',
        endTime: '2025-12-06T22:00:00Z',
      ),
      UserShift(
        id: 6,
        userId: 1,
        shiftId: 1,
        dayApply: now.add(const Duration(days: 3)),
        userName: 'Annette Black',
        shiftName: 'Ca sáng',
        startTime: '2025-12-07T08:00:00Z',
        endTime: '2025-12-07T12:00:00Z',
      ),
      UserShift(
        id: 7,
        userId: 1,
        shiftId: 2,
        dayApply: now.add(const Duration(days: 5)),
        userName: 'Annette Black',
        shiftName: 'Ca chiều',
        startTime: '2025-12-09T13:00:00Z',
        endTime: '2025-12-09T17:00:00Z',
      ),
    ];
  }

  String _getVietnameseMonth(int month) {
    const months = [
      'Tháng 1',
      'Tháng 2',
      'Tháng 3',
      'Tháng 4',
      'Tháng 5',
      'Tháng 6',
      'Tháng 7',
      'Tháng 8',
      'Tháng 9',
      'Tháng 10',
      'Tháng 11',
      'Tháng 12'
    ];
    return months[month - 1];
  }

  String _getVietnameseDayOfWeek(int weekday) {
    const days = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật'
    ];
    return days[(weekday - 1) % 7];
  }

  DateTime _startOfWeek(DateTime d) =>
      DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));
  DateTime _firstDayOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
  DateTime _lastDayOfMonth(DateTime d) => DateTime(d.year, d.month + 1, 0);

  List<UserShift> _getEventsForDay(DateTime day) {
    final k = DateTime(day.year, day.month, day.day);
    return _groupedEvents[k] ?? [];
  }

  void _showDayDetails(DateTime day) {
    final events = _getEventsForDay(day);
    if (events.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có lịch làm việc trong ngày này')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Lịch ngày ${DateFormat('dd/MM/yyyy').format(day)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: events.map((e) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (e.shiftName != null)
                        Row(
                          children: [
                            const Icon(Icons.access_time,
                                color: AppTheme.primaryColor, size: 20),
                            const SizedBox(width: 8),
                            Text(e.shiftName!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      if (e.startTime != null && e.endTime != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 28, top: 8),
                          child: Text(
                              '${_formatTime(e.startTime!)} - ${_formatTime(e.endTime!)}'),
                        ),
                      if (e.userName != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.person,
                                  color: AppTheme.primaryColor, size: 20),
                              const SizedBox(width: 8),
                              Text(e.userName!),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'))
        ],
      ),
    );
  }

  String _formatTime(String iso) {
    try {
      return DateFormat('HH:mm').format(DateTime.parse(iso));
    } catch (_) {
      return iso;
    }
  }

  Widget _buildModeButton(ViewMode mode, String label) {
    final sel = _viewMode == mode;
    return InkWell(
      onTap: () => setState(() {
        _viewMode = mode;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.primaryColor),
        ),
        child: Text(label,
            style:
                TextStyle(color: sel ? Colors.white : AppTheme.primaryColor)),
      ),
    );
  }

  Widget _buildDayList(List<DateTime> sortedDays) {
    return Column(
      children: sortedDays.map((day) {
        final dayShifts = _groupedEvents[day] ?? [];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CustomCard(
            child: InkWell(
              onTap: () => _showDayDetails(day),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                              color: AppTheme.primaryLight,
                              borderRadius: BorderRadius.circular(8)),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('dd').format(day),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: AppTheme.primaryColor),
                                ),
                                Text(
                                  _getVietnameseMonth(day.month),
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primaryColor),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getVietnameseDayOfWeek(day.weekday),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${dayShifts.length} ca làm',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    ...dayShifts.map((shift) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time,
                                size: 16, color: AppTheme.primaryColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (shift.shiftName != null)
                                    Text(shift.shiftName!,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                  if (shift.startTime != null &&
                                      shift.endTime != null)
                                    Text(
                                      '${_formatTime(shift.startTime!)} - ${_formatTime(shift.endTime!)}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600]),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeekView() {
    final start = _startOfWeek(_focusedDay);
    final days = List.generate(7, (i) => start.add(Duration(days: i)));
    return LayoutBuilder(builder: (context, constraints) {
      final itemW =
          ((constraints.maxWidth * 0.22).clamp(80.0, 140.0)).toDouble();
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: days.map((d) {
            final events = _getEventsForDay(d);
            return GestureDetector(
              onTap: () => _showDayDetails(d),
              child: Container(
                width: itemW,
                margin: const EdgeInsets.only(right: 8),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('dd').format(d),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getVietnameseDayOfWeek(d.weekday),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (events.isNotEmpty)
                      ...events.take(3).map((e) => Container(
                            width: itemW - 8,
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Text(
                              e.shiftName ?? '',
                              style: const TextStyle(fontSize: 11),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                    else
                      Container(
                        width: itemW - 8,
                        height: 40,
                        alignment: Alignment.center,
                        child: Text('Không có',
                            style: TextStyle(
                                color: Colors.grey[400], fontSize: 11)),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildMonthView() {
    final first = _firstDayOfMonth(_focusedDay);
    final last = _lastDayOfMonth(_focusedDay);
    final firstWeekday = first.weekday;
    final totalDays = last.day;
    final items = <DateTime?>[];
    for (var i = 1; i < firstWeekday; i++) items.add(null);
    for (var d = 1; d <= totalDays; d++)
      items.add(DateTime(first.year, first.month, d));

    return LayoutBuilder(builder: (context, constraints) {
      return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7, childAspectRatio: 1.0),
        itemBuilder: (context, index) {
          final day = items[index];
          if (day == null) return const SizedBox.shrink();
          final events = _getEventsForDay(day);
          return GestureDetector(
            onTap: () => _showDayDetails(day),
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: events.isNotEmpty
                        ? AppTheme.primaryColor
                        : Colors.transparent),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${day.day}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (events.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: events
                            .take(2)
                            .map((e) => Text(e.shiftName ?? '',
                                style: const TextStyle(fontSize: 11),
                                overflow: TextOverflow.ellipsis))
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: AppTheme.errorColor),
          const SizedBox(height: 16),
          Text(_errorMessage ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 32),
          CustomButton(
              text: 'Thử lại', icon: Icons.refresh, onPressed: _loadSchedule),
        ],
      ),
    );
  }

  Widget _buildScheduleWidget() {
    if (_groupedEvents.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('Không có lịch làm việc',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }

    final sortedDays = _groupedEvents.keys.toList()..sort();

    return LayoutBuilder(builder: (context, constraints) {
      return Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      setState(() {
                        if (_viewMode == ViewMode.month) {
                          _focusedDay =
                              DateTime(_focusedDay.year, _focusedDay.month - 1);
                        } else if (_viewMode == ViewMode.week) {
                          _focusedDay =
                              _focusedDay.subtract(const Duration(days: 7));
                        } else {
                          _focusedDay =
                              _focusedDay.subtract(const Duration(days: 1));
                        }
                      });
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _viewMode == ViewMode.month
                            ? '${_getVietnameseMonth(_focusedDay.month)} ${_focusedDay.year}'
                            : _viewMode == ViewMode.week
                                ? 'Tuần của ${DateFormat('dd/MM').format(_startOfWeek(_focusedDay))}'
                                : DateFormat('dd MMM yyyy').format(_focusedDay),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () {
                      setState(() {
                        if (_viewMode == ViewMode.month) {
                          _focusedDay =
                              DateTime(_focusedDay.year, _focusedDay.month + 1);
                        } else if (_viewMode == ViewMode.week) {
                          _focusedDay =
                              _focusedDay.add(const Duration(days: 7));
                        } else {
                          _focusedDay =
                              _focusedDay.add(const Duration(days: 1));
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildModeButton(ViewMode.day, 'Ngày'),
                  const SizedBox(width: 8),
                  _buildModeButton(ViewMode.week, 'Tuần'),
                  const SizedBox(width: 8),
                  _buildModeButton(ViewMode.month, 'Tháng'),
                ],
              ),
            ),
            Expanded(
              child: _viewMode == ViewMode.day
                  ? SingleChildScrollView(child: _buildDayList(sortedDays))
                  : _viewMode == ViewMode.week
                      ? SizedBox(
                          height: constraints.maxHeight * 0.35,
                          child: _buildWeekView())
                      : _buildMonthView(),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Lịch làm việc',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: false,
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh, color: Colors.black),
              onPressed: _loadSchedule)
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _buildScheduleWidget(),
    );
  }
}
