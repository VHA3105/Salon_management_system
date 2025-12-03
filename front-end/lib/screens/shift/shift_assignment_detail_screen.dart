import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './models/shift_model.dart';
import './provider/shift_provider.dart';
import './provider/shift_assignment_provider.dart';

class ShiftAssignmentDetailScreen extends StatefulWidget {
  final Shift? shift;

  const ShiftAssignmentDetailScreen({Key? key, this.shift}) : super(key: key);

  @override
  State<ShiftAssignmentDetailScreen> createState() =>
      _ShiftAssignmentDetailScreenState();
}

class _ShiftAssignmentDetailScreenState
    extends State<ShiftAssignmentDetailScreen> {
  // Support selecting multiple shifts
  Set<int> _selectedShiftIds = {};
  final TextEditingController _searchController = TextEditingController();
  // Support selecting multiple dates
  final Set<DateTime> _selectedDates = {DateTime.now()};

  @override
  void initState() {
    super.initState();
    final firstId = widget.shift?.id ?? (Shift.sampleShifts.first.id ?? 1);
    _selectedShiftIds = {firstId};
    // _selectedDates initialized above
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Xếp nhân viên vào ca'),
        centerTitle: true,
      ),
      body: Consumer2<ShiftProvider, ShiftAssignmentProvider>(
        builder: (context, shiftProvider, assignmentProvider, _) {
          return Column(
            children: [
              // Chọn ca
              _buildShiftSelector(shiftProvider),

              // Chọn ngày
              _buildDateSelector(),

              // Danh sách nhân viên
              _buildEmployeeList(assignmentProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShiftSelector(ShiftProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chọn ca làm việc',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          // Multi-select shifts via chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.shifts.map((shift) {
              final id = shift.id ?? -1;
              final selected = _selectedShiftIds.contains(id);
              return FilterChip(
                label: Text(shift.name),
                selected: selected,
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _selectedShiftIds.add(id);
                    } else {
                      _selectedShiftIds.remove(id);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          // Summary for selected shifts
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _selectedShiftIds.length == 1
                          ? provider.shifts
                              .firstWhere((s) =>
                                  (s.id ?? -1) == _selectedShiftIds.first)
                              .name
                          : 'Đã chọn ${_selectedShiftIds.length} ca',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _selectedShiftIds.length == 1
                          ? 'Tổng: ${provider.shifts.firstWhere((s) => (s.id ?? -1) == _selectedShiftIds.first).totalHours.toStringAsFixed(1)} giờ'
                          : 'Nhiều ca được chọn',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _selectedShiftIds.any((id) => provider.shifts
                            .firstWhere((s) => (s.id ?? -1) == id)
                            .isOvertime)
                        ? 'Có tăng ca'
                        : 'Thường',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Chọn ngày',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                  onPressed: () => _addDate(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Thêm ngày')),
              const SizedBox(width: 8),
              if (_selectedDates.isNotEmpty)
                TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedDates.clear();
                      });
                    },
                    child: const Text('Xóa tất cả')),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _selectedDates.map((d) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text('${d.day}/${d.month}/${d.year}'),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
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

  Widget _buildEmployeeList(ShiftAssignmentProvider assignmentProvider) {
    final employees = ShiftAssignment.sampleEmployees;
    // Determine which employees are already assigned to any selected shift on any selected date
    final assignments = assignmentProvider.assignments;
    final assignedEmployeeIds = <int>{};
    for (final a in assignments) {
      final matchShift = _selectedShiftIds.contains(a.shift.id ?? -1);
      final matchDate = _selectedDates.any((d) =>
          d.year == a.date.year &&
          d.month == a.date.month &&
          d.day == a.date.day);
      if (matchShift && matchDate) assignedEmployeeIds.add(a.employee.id);
    }

    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Text(
              'Nhân viên có sẵn (${employees.length - assignedEmployeeIds.length}/${employees.length})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: employees.length,
              itemBuilder: (context, index) {
                final employee = employees[index];
                final isAssigned = assignedEmployeeIds.contains(employee.id);

                return _buildEmployeeCard(
                  employee,
                  isAssigned,
                  assignmentProvider,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(
    Employee employee,
    bool isAssigned,
    ShiftAssignmentProvider assignmentProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(employee.avatar),
          radius: 24,
        ),
        title: Text(
          employee.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(employee.role),
        trailing: isAssigned
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Đã xếp',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              )
            : ElevatedButton.icon(
                onPressed: () {
                  _assignEmployee(employee, assignmentProvider);
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Xếp'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
        onTap: isAssigned
            ? () {
                _showAssignmentOptions(employee, assignmentProvider);
              }
            : null,
      ),
    );
  }

  void _assignEmployee(
    Employee employee,
    ShiftAssignmentProvider assignmentProvider,
  ) {
    // Prepare assignments using shifts from provider
    final shiftProvider = Provider.of<ShiftProvider>(context, listen: false);
    final shifts = shiftProvider.shifts;
    final existing = assignmentProvider.getAssignmentsByEmployee(employee.id);

    final List<ShiftAssignment> toAdd = [];
    int duplicates = 0;
    int conflicts = 0;

    bool timeOverlap(Shift a, Shift b) {
      int toMin(TimeOfDay t) => t.hour * 60 + t.minute;
      int aS = toMin(a.startTime), aE = toMin(a.endTime);
      int bS = toMin(b.startTime), bE = toMin(b.endTime);
      if (aE <= aS) aE += 1440;
      if (bE <= bS) bE += 1440;
      final aRanges = [
        [aS, aE],
        [aS + 1440, aE + 1440]
      ];
      final bRanges = [
        [bS, bE],
        [bS + 1440, bE + 1440]
      ];
      for (final ar in aRanges) {
        for (final br in bRanges) {
          final start = ar[0] > br[0] ? ar[0] : br[0];
          final end = ar[1] < br[1] ? ar[1] : br[1];
          if (start < end) return true;
        }
      }
      return false;
    }

    for (final sid in _selectedShiftIds) {
      final shift = shifts.firstWhere((s) => (s.id ?? -1) == sid,
          orElse: () => shifts.first);
      for (final d in _selectedDates) {
        final duplicate = existing.any((a) =>
            a.shift.id == shift.id &&
            a.date.year == d.year &&
            a.date.month == d.month &&
            a.date.day == d.day);
        if (duplicate) {
          duplicates++;
          continue;
        }

        final conflict = existing.any((a) {
          final sameDate = a.date.year == d.year &&
              a.date.month == d.month &&
              a.date.day == d.day;
          if (!sameDate) return false;
          return timeOverlap(a.shift, shift);
        });

        if (conflict) {
          conflicts++;
          continue;
        }

        toAdd.add(ShiftAssignment(
            id: 0,
            shift: shift,
            employee: employee,
            date: d,
            status: 'scheduled'));
      }
    }

    // Show confirmation dialog summarizing actions
    if (toAdd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Không có phân công mới. Trùng: $duplicates, Xung đột: $conflicts'),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 2),
      ));
      return;
    }

    showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Xác nhận tạo phân công'),
          content: Text(
              'Sẽ thêm ${toAdd.length} phân công. Bỏ qua $duplicates trùng và $conflicts xung đột. Tiếp tục?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Hủy')),
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Xác nhận')),
          ],
        );
      },
    ).then((confirmed) {
      if (confirmed != true) return;
      for (final a in toAdd) {
        assignmentProvider.addAssignment(a);
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Đã thêm ${toAdd.length} phân công (Trùng: $duplicates, Xung đột: $conflicts)'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ));
      setState(() {});
    });
  }

  void _showAssignmentOptions(
    Employee employee,
    ShiftAssignmentProvider assignmentProvider,
  ) {
    // find first matching assignment for this employee within selected shifts/dates
    final assignment = assignmentProvider.assignments.firstWhere((a) {
      final matchEmployee = a.employee.id == employee.id;
      final matchShift = _selectedShiftIds.contains(a.shift.id ?? -1);
      final matchDate = _selectedDates.any((d) =>
          d.year == a.date.year &&
          d.month == a.date.month &&
          d.day == a.date.day);
      return matchEmployee && matchShift && matchDate;
    });

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${employee.name} - ${assignment.shift.name}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text('Đã hoàn thành'),
              onTap: () {
                assignmentProvider.updateAssignmentStatus(
                  assignment.id,
                  'completed',
                );
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.login, color: Colors.blue),
              title: const Text('Đã vào làm'),
              onTap: () {
                assignmentProvider.checkIn(assignment.id);
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.purple),
              title: const Text('Vừa tan ca'),
              onTap: () {
                assignmentProvider.checkOut(assignment.id);
                Navigator.pop(context);
                setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.red),
              title: const Text('Vắng mặt'),
              onTap: () {
                assignmentProvider.markAbsent(assignment.id);
                Navigator.pop(context);
                setState(() {});
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Xóa phân công'),
              onTap: () {
                assignmentProvider.deleteAssignment(assignment.id);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã xóa phân công'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
