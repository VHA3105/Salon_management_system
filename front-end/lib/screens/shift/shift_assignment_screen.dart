import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shift/models/shift_model.dart';
import '../shift/provider/shift_provider.dart';
import '../shift/provider/shift_assignment_provider.dart';

class ShiftAssignmentScreen extends StatefulWidget {
  const ShiftAssignmentScreen({Key? key}) : super(key: key);

  @override
  State<ShiftAssignmentScreen> createState() => _ShiftAssignmentScreenState();
}

class _ShiftAssignmentScreenState extends State<ShiftAssignmentScreen> {
  String _selectedTab = 'all'; // 'all', 'checked_in', 'absent', 'completed'
  // Support multiple selected dates for scheduling
  final Set<DateTime> _selectedDates = {DateTime.now()};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xếp ca nhân viên'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/shift-assignment-detail');
            },
          ),
        ],
      ),
      body: Consumer2<ShiftProvider, ShiftAssignmentProvider>(
        builder: (context, shiftProvider, assignmentProvider, _) {
          return Column(
            children: [
              // Thanh ngày (hỗ trợ chọn nhiều ngày)
              _buildDateSelector(),

              // Thống kê
              _buildStatistics(assignmentProvider),

              // Tab lọc
              _buildFilterTabs(assignmentProvider),

              // Danh sách phân công
              Expanded(
                child: _buildAssignmentList(assignmentProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/shift-assignment-detail');
        },
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blue[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.blue),
              const SizedBox(width: 12),
              const Text('Ngày đã chọn',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _addDate(context),
                icon: const Icon(Icons.add),
                label: const Text('Thêm ngày'),
              ),
              const SizedBox(width: 8),
              if (_selectedDates.isNotEmpty)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedDates.clear();
                    });
                  },
                  child: const Text('Xóa tất cả'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(14, (index) {
                final date = DateTime.now().add(Duration(days: index));
                final isSelected = _selectedDates.any((d) =>
                    d.year == date.year &&
                    d.month == date.month &&
                    d.day == date.day);

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedDates.removeWhere((d) =>
                              d.year == date.year &&
                              d.month == date.month &&
                              d.day == date.day);
                        } else {
                          _selectedDates
                              .add(DateTime(date.year, date.month, date.day));
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color:
                                isSelected ? Colors.blue : Colors.grey[300]!),
                      ),
                      child: Column(
                        children: [
                          Text(
                            [
                              'CN',
                              'HN',
                              'TH',
                              'BT',
                              'TN',
                              'ST',
                              'BC'
                            ][index % 7],
                            style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? Colors.white : Colors.grey),
                          ),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    isSelected ? Colors.white : Colors.black),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // Add or toggle a single date via native date picker
  Future<void> _addDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2026),
    );

    if (picked != null) {
      setState(() {
        final normalized = DateTime(picked.year, picked.month, picked.day);
        if (_selectedDates.any((d) =>
            d.year == normalized.year &&
            d.month == normalized.month &&
            d.day == normalized.day)) {
          _selectedDates.removeWhere((d) =>
              d.year == normalized.year &&
              d.month == normalized.month &&
              d.day == normalized.day);
        } else {
          _selectedDates.add(normalized);
        }
      });
    }
  }

  // (single-date picker removed; use multi-date selector `_addDate`)

  Widget _buildStatistics(ShiftAssignmentProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Tổng cộng',
            '${provider.totalAssignments}',
            Icons.people,
            Colors.blue,
          ),
          _buildStatItem(
            'Đã vào',
            '${provider.getCheckedInCount()}',
            Icons.login,
            Colors.green,
          ),
          _buildStatItem(
            'Hoàn tất',
            '${provider.getCompletedCount()}',
            Icons.check_circle,
            Colors.teal,
          ),
          _buildStatItem(
            'Vắng',
            '${provider.getAbsentCount()}',
            Icons.cancel,
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildFilterTabs(ShiftAssignmentProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildTabButton('all', 'Tất cả'),
            const SizedBox(width: 8),
            _buildTabButton('checked_in', 'Đã vào'),
            const SizedBox(width: 8),
            _buildTabButton('completed', 'Hoàn tất'),
            const SizedBox(width: 8),
            _buildTabButton('absent', 'Vắng'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String tabName, String label) {
    final isSelected = _selectedTab == tabName;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedTab = tabName;
        });
      },
      backgroundColor: Colors.grey[200],
      selectedColor: Colors.blue[200],
    );
  }

  Widget _buildAssignmentList(ShiftAssignmentProvider provider) {
    // Aggregate assignments for all selected dates
    List<ShiftAssignment> assignments = [];
    if (_selectedDates.isEmpty) {
      // fallback: show nothing
      assignments = [];
    } else {
      for (final d in _selectedDates) {
        assignments.addAll(provider.getAssignmentsByDate(d));
      }
      // remove duplicates by id
      final map = <int, ShiftAssignment>{};
      for (final a in assignments) {
        map[a.id] = a;
      }
      assignments = map.values.toList();
    }

    // Lọc theo tab
    if (_selectedTab != 'all') {
      assignments = assignments.where((a) => a.status == _selectedTab).toList();
    }

    // Sắp xếp theo giờ bắt đầu ca
    assignments.sort((a, b) {
      final aStart = a.shift.startTime.hour * 60 + a.shift.startTime.minute;
      final bStart = b.shift.startTime.hour * 60 + b.shift.startTime.minute;
      return aStart.compareTo(bStart);
    });

    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_ind,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _selectedTab == 'all'
                  ? 'Chưa có phân công cho ngày này'
                  : 'Không có dữ liệu',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        final assignment = assignments[index];
        return _buildAssignmentCard(context, assignment, provider);
      },
    );
  }

  Widget _buildAssignmentCard(
    BuildContext context,
    ShiftAssignment assignment,
    ShiftAssignmentProvider provider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(assignment.employee.avatar),
          radius: 24,
        ),
        title: Text(
          assignment.employee.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: assignment.shift.color?.withAlpha(51) ??
                        Colors.blue.withAlpha(51),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    assignment.shift.name,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: assignment.shift.color ?? Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${assignment.shift.startTime.to24Hour()} - ${assignment.shift.endTime.to24Hour()}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              assignment.employee.role,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: _buildStatusBadge(assignment.status),
        onTap: () {
          _showAssignmentActions(context, assignment, provider);
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String label;
    IconData icon;

    switch (status) {
      case 'completed':
        bgColor = Colors.green;
        textColor = Colors.white;
        label = 'Hoàn';
        icon = Icons.check_circle;
        break;
      case 'checked_in':
        bgColor = Colors.blue;
        textColor = Colors.white;
        label = 'Đã vào';
        icon = Icons.login;
        break;
      case 'absent':
        bgColor = Colors.red;
        textColor = Colors.white;
        label = 'Vắng';
        icon = Icons.cancel;
        break;
      default:
        bgColor = Colors.grey;
        textColor = Colors.white;
        label = 'Sắp';
        icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignmentActions(
    BuildContext context,
    ShiftAssignment assignment,
    ShiftAssignmentProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              assignment.employee.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${assignment.shift.name} - ${assignment.shift.startTime.to24Hour()} - ${assignment.shift.endTime.to24Hour()}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const Divider(height: 24),
            // Scheduling actions: change shifts or apply assignment to multiple dates
            ListTile(
              leading: const Icon(Icons.swap_horiz, color: Colors.blue),
              title: const Text('Thay ca (chọn nhiều ca)'),
              onTap: () async {
                Navigator.pop(context);
                final shifts =
                    Provider.of<ShiftProvider>(context, listen: false).shifts;
                final selected = <int>{assignment.shift.id ?? -1};

                await showDialog<void>(
                  context: context,
                  builder: (ctx) {
                    return StatefulBuilder(builder: (ctx, setSt) {
                      return AlertDialog(
                        title: const Text('Chọn ca (có thể chọn nhiều)'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: shifts.map((s) {
                              final isSel = selected.contains(s.id ?? -1);
                              return CheckboxListTile(
                                value: isSel,
                                title: Text(
                                    '${s.name} (${s.startTime.to24Hour()} - ${s.endTime.to24Hour()})'),
                                onChanged: (v) => setSt(() {
                                  if (v == true) {
                                    selected.add(s.id ?? -1);
                                  } else {
                                    selected.remove(s.id ?? -1);
                                  }
                                }),
                              );
                            }).toList(),
                          ),
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Hủy')),
                          TextButton(
                              onPressed: () {
                                // apply: replace original assignment with selected shifts for same date
                                provider.deleteAssignment(assignment.id);
                                for (final sid in selected) {
                                  final s = shifts.firstWhere(
                                      (x) => x.id == sid,
                                      orElse: () => assignment.shift);
                                  provider.addAssignment(ShiftAssignment(
                                    id: 0,
                                    shift: s,
                                    employee: assignment.employee,
                                    date: assignment.date,
                                    status: 'scheduled',
                                  ));
                                }
                                Navigator.of(ctx).pop();
                                setState(() {});
                              },
                              child: const Text('Áp dụng')),
                        ],
                      );
                    });
                  },
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.calendar_today, color: Colors.green),
              title: const Text('Áp dụng cho nhiều ngày'),
              onTap: () async {
                Navigator.pop(context);
                // show a simple multi-date picker (next 30 days)
                final candidates = List.generate(
                    30, (i) => DateTime.now().add(Duration(days: i)));
                final selectedDates = <DateTime>{};

                await showDialog<void>(
                  context: context,
                  builder: (ctx) {
                    return StatefulBuilder(builder: (ctx, setSt) {
                      return AlertDialog(
                        title: const Text('Chọn ngày (có thể chọn nhiều)'),
                        content: SizedBox(
                          width: double.maxFinite,
                          child: SingleChildScrollView(
                            child: Column(
                              children: candidates.map((d) {
                                final key = DateTime(d.year, d.month, d.day);
                                final isSel = selectedDates.any((sd) =>
                                    sd.year == key.year &&
                                    sd.month == key.month &&
                                    sd.day == key.day);
                                return CheckboxListTile(
                                  value: isSel,
                                  title: Text(
                                      '${key.day}/${key.month}/${key.year}'),
                                  onChanged: (v) => setSt(() {
                                    if (v == true) {
                                      selectedDates.add(key);
                                    } else {
                                      selectedDates.removeWhere((sd) =>
                                          sd.year == key.year &&
                                          sd.month == key.month &&
                                          sd.day == key.day);
                                    }
                                  }),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Hủy')),
                          TextButton(
                              onPressed: () {
                                for (final d in selectedDates) {
                                  provider.addAssignment(ShiftAssignment(
                                    id: 0,
                                    shift: assignment.shift,
                                    employee: assignment.employee,
                                    date: d,
                                    status: 'scheduled',
                                  ));
                                }
                                Navigator.of(ctx).pop();
                                setState(() {});
                              },
                              child: const Text('Áp dụng')),
                        ],
                      );
                    });
                  },
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Xóa phân công'),
              onTap: () {
                provider.deleteAssignment(assignment.id);
                Navigator.pop(context);
                setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}
