import 'package:flutter/material.dart';
import './models/shift_model.dart';
import './services/shift_service.dart';
import 'shift_form_screen.dart';

class ShiftListScreen extends StatefulWidget {
  const ShiftListScreen({Key? key}) : super(key: key);

  @override
  _ShiftListScreenState createState() => _ShiftListScreenState();
}

class _ShiftListScreenState extends State<ShiftListScreen> {
  final ShiftService _service = ShiftService();
  late Future<List<Shift>> _shiftList;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      _shiftList = _service.getShifts();
    });
  }

  // Helper format giờ hiển thị ra List
  String _formatTimeDisplay(BuildContext context, String isoTime) {
    final dt = DateTime.parse(isoTime).toLocal();
    final time = TimeOfDay(hour: dt.hour, minute: dt.minute);
    return time.format(context);
  }

  void _navigateToForm({Shift? shift}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ShiftFormScreen(shift: shift)),
    );
    if (result == true) _refreshList();
  }

  void _deleteShift(int id) async {
    try {
      await _service.deleteShift(id);
      _refreshList();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã xóa ca làm việc')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý Ca Làm Việc')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Shift>>(
        future: _shiftList,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Chưa có ca làm việc nào'));
          }

          final shifts = snapshot.data!;
          return ListView.builder(
            itemCount: shifts.length,
            itemBuilder: (context, index) {
              final shift = shifts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: Icon(
                    Icons.access_time_filled,
                    color: shift.isOvertime ? Colors.orange : Colors.blue,
                    size: 40,
                  ),
                  title: Text(
                    shift.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_formatTimeDisplay(context, shift.startTime)} - ${_formatTimeDisplay(context, shift.endTime)}',
                        style: const TextStyle(
                            fontSize: 16, color: Colors.black87),
                      ),
                      Text(
                          'Nghỉ: ${shift.breakMinutes} phút ${shift.isOvertime ? "| Tăng ca" : ""}'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'edit') _navigateToForm(shift: shift);
                      if (val == 'delete') _deleteShift(shift.id!);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Sửa')),
                      const PopupMenuItem(
                          value: 'delete',
                          child:
                              Text('Xóa', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
