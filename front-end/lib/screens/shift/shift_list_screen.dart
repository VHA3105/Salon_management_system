import 'package:flutter/material.dart';
import './models/shift_model.dart';
import 'package:provider/provider.dart';
import '../shift/provider/shift_provider.dart';
import '../shift/provider/shift_assignment_provider.dart';

class ShiftListScreen extends StatefulWidget {
  const ShiftListScreen({Key? key}) : super(key: key);

  @override
  State<ShiftListScreen> createState() => _ShiftListScreenState();
}

class _ShiftListScreenState extends State<ShiftListScreen> {
  String _sortOption = 'startTime';
  bool _filterOvertime = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      Provider.of<ShiftProvider>(context, listen: false)
          .setSearchQuery(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản Lý Ca Làm Việc'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/shift-form');
            },
          ),
        ],
      ),
      body: Consumer2<ShiftProvider, ShiftAssignmentProvider>(
        builder: (context, shiftProvider, assignmentProvider, _) {
          return Column(
            children: [
              // Thanh tìm kiếm
              _buildSearchBar(),

              // Thanh lọc và sắp xếp
              _buildFilterBar(shiftProvider),

              // Thống kê
              _buildStatistics(shiftProvider),

              // Danh sách ca
              Expanded(
                child: _buildShiftList(shiftProvider, assignmentProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/shift-form');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm ca làm việc...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
    );
  }

  Widget _buildFilterBar(ShiftProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Dropdown sắp xếp
          Expanded(
            child: DropdownButton<String>(
              value: _sortOption,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: 'startTime',
                  child: Text('Sắp xếp: Theo giờ'),
                ),
                DropdownMenuItem(
                  value: 'name',
                  child: Text('Sắp xếp: Theo tên'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _sortOption = value;
                  });
                  provider.setSortBy(value);
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          // Nút lọc tăng ca
          FilterChip(
            label: const Text('Tăng ca'),
            selected: _filterOvertime,
            onSelected: (selected) {
              setState(() {
                _filterOvertime = selected;
              });
            },
            backgroundColor: Colors.grey[200],
            selectedColor: Colors.orange[200],
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(ShiftProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue[50],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Tổng số ca',
            '${provider.totalShifts}',
            Icons.schedule,
            Colors.blue,
          ),
          _buildStatItem(
            'Tăng ca',
            '${provider.totalOvertimeShifts}',
            Icons.warning,
            Colors.orange,
          ),
          _buildStatItem(
            'Tổng giờ',
            '${provider.totalWorkingHours.toStringAsFixed(1)}h',
            Icons.timer,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildShiftList(
      ShiftProvider provider, ShiftAssignmentProvider assignmentProvider) {
    final shifts = provider.getFilteredShifts();
    final filteredShifts =
        _filterOvertime ? shifts.where((s) => s.isOvertime).toList() : shifts;

    if (filteredShifts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Chưa có ca làm việc nào',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text('Nhấn nút + để thêm ca mới'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredShifts.length,
      itemBuilder: (context, index) {
        final shift = filteredShifts[index];
        return _buildShiftCard(context, shift, provider, assignmentProvider);
      },
    );
  }

  Widget _buildShiftCard(BuildContext context, Shift shift,
      ShiftProvider provider, ShiftAssignmentProvider assignmentProvider) {
    final assignmentCount =
        assignmentProvider.getAssignmentsByShift(shift.id ?? 0).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          _showShiftDetails(context, shift, assignmentProvider);
        },
        child: ListTile(
          leading: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: shift.color?.withAlpha(51) ?? Colors.blue.withAlpha(51),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              shift.isOvertime ? Icons.warning : Icons.schedule,
              color: shift.color ?? Colors.blue,
              size: 30,
            ),
          ),
          title: Text(
            shift.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: shift.isOvertime ? Colors.orange[800] : Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                '${shift.startTime.to24Hour()} - ${shift.endTime.to24Hour()}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'Nghỉ: ${shift.breakMinutes} phút',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 8),
                  if (shift.totalHours > 0)
                    Text(
                      '• ${shift.totalHours.toStringAsFixed(1)} giờ',
                      style: const TextStyle(fontSize: 12),
                    ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$assignmentCount nhân viên',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.green[800],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                Navigator.pushNamed(
                  context,
                  '/shift-form',
                  arguments: shift,
                );
              } else if (value == 'delete') {
                _showDeleteDialog(context, shift, provider);
              } else if (value == 'assign') {
                Navigator.pushNamed(
                  context,
                  '/shift-assignment-detail',
                  arguments: shift,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'assign',
                child: Row(
                  children: [
                    Icon(Icons.person_add, size: 20),
                    SizedBox(width: 8),
                    Text('Xếp nhân viên'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Sửa'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text('Xóa', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context, Shift shift, ShiftProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa ca "${shift.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('HỦY'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteShift(shift.id!);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Đã xóa ca "${shift.name}"'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('XÓA', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showShiftDetails(BuildContext context, Shift shift,
      ShiftAssignmentProvider assignmentProvider) {
    final assignments = assignmentProvider.getAssignmentsByShift(shift.id ?? 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    shift.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: shift.isOvertime
                          ? Colors.orange[100]
                          : Colors.blue[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      shift.isOvertime ? 'TĂNG CA' : 'CA THƯỜNG',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: shift.isOvertime
                            ? Colors.orange[800]
                            : Colors.blue[800],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildDetailItem('⏰ Giờ bắt đầu', shift.startTime.to24Hour()),
              _buildDetailItem('⏰ Giờ kết thúc', shift.endTime.to24Hour()),
              _buildDetailItem(
                  '☕ Thời gian nghỉ', '${shift.breakMinutes} phút'),
              _buildDetailItem('⏱️ Tổng thời gian',
                  '${shift.totalHours.toStringAsFixed(1)} giờ'),
              const Divider(height: 24),
              Text(
                'Nhân viên được xếp (${assignments.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (assignments.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Chưa có nhân viên nào được xếp cho ca này',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                )
              else
                ...assignments.map((assignment) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: NetworkImage(
                              assignment.employee.avatar,
                            ),
                            radius: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  assignment.employee.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  assignment.employee.role,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildStatusBadge(assignment.status),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      '/shift-form',
                      arguments: shift,
                    );
                  },
                  child: const Text('CHỈNH SỬA CA LÀM VIỆC'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;

    switch (status) {
      case 'completed':
        color = Colors.green;
        label = 'Hoàn';
        break;
      case 'checked_in':
        color = Colors.blue;
        label = 'Vào';
        break;
      case 'absent':
        color = Colors.red;
        label = 'Vắng';
        break;
      default:
        color = Colors.grey;
        label = 'Sắp';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(51),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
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
