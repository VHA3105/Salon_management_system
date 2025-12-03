import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final List<Map<String, dynamic>> _attendanceList = [
    {
      'name': 'Nguyễn Văn A',
      'role': 'Kỹ thuật viên',
      'checkIn': '08:00',
      'checkOut': null,
      'status': 'working',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Trần Thị B',
      'role': 'Quản lý',
      'checkIn': '08:05',
      'checkOut': null,
      'status': 'working',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Lê Văn C',
      'role': 'Kỹ thuật viên',
      'checkIn': '08:30',
      'checkOut': '18:00',
      'status': 'completed',
      'avatar': AppConstants.defaultAvatar,
    },
    {
      'name': 'Phạm Thị D',
      'role': 'Lễ tân',
      'checkIn': null,
      'checkOut': null,
      'status': 'absent',
      'avatar': AppConstants.defaultAvatar,
    },
  ];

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
          'Chấm công',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon:
                const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
            onPressed: () {
              // Show date picker
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Date and Summary
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.today, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Hôm nay, 15/10/2025',
                      style: AppTheme.headlineSmall.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Có mặt',
                        count: _attendanceList
                            .where((a) => a['checkIn'] != null)
                            .length,
                        icon: Icons.check_circle,
                        color: AppTheme.successColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Vắng mặt',
                        count: _attendanceList
                            .where((a) => a['status'] == 'absent')
                            .length,
                        icon: Icons.cancel,
                        color: AppTheme.errorColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        label: 'Tổng số',
                        count: _attendanceList.length,
                        icon: Icons.people,
                        color: AppTheme.infoColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Attendance List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              itemCount: _attendanceList.length,
              itemBuilder: (context, index) {
                final attendance = _attendanceList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildAttendanceCard(attendance, index),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showCheckInOutDialog();
        },
        icon: const Icon(Icons.access_time),
        label: const Text('Chấm công'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> attendance, int index) {
    final status = attendance['status'] as String;
    Color statusColor;
    String statusText;

    switch (status) {
      case 'working':
        statusColor = AppTheme.successColor;
        statusText = 'Đang làm';
        break;
      case 'completed':
        statusColor = AppTheme.infoColor;
        statusText = 'Đã về';
        break;
      case 'absent':
        statusColor = AppTheme.errorColor;
        statusText = 'Vắng';
        break;
      default:
        statusColor = AppTheme.textSecondary;
        statusText = 'Chưa xác định';
    }

    return CustomCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(attendance['avatar']),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendance['name'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  attendance['role'],
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (attendance['checkIn'] != null) ...[
                      const Icon(Icons.login,
                          size: 14, color: AppTheme.successColor),
                      const SizedBox(width: 4),
                      Text(
                        attendance['checkIn'],
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.successColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (attendance['checkOut'] != null) ...[
                      const Icon(Icons.logout,
                          size: 14, color: AppTheme.errorColor),
                      const SizedBox(width: 4),
                      Text(
                        attendance['checkOut'],
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.errorColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    if (attendance['checkIn'] != null &&
                        attendance['checkOut'] != null) ...[
                      const SizedBox(width: 12),
                      Text(
                        '(${_calculateWorkHours(attendance['checkIn'], attendance['checkOut'])} giờ)',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              if (status == 'working') ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    _showCheckOutConfirmation(index);
                  },
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Check-out',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _calculateWorkHours(String checkIn, String checkOut) {
    // Simple calculation - in real app, parse times properly
    final checkInParts = checkIn.split(':');
    final checkOutParts = checkOut.split(':');
    final checkInMinutes =
        int.parse(checkInParts[0]) * 60 + int.parse(checkInParts[1]);
    final checkOutMinutes =
        int.parse(checkOutParts[0]) * 60 + int.parse(checkOutParts[1]);
    final diffMinutes = checkOutMinutes - checkInMinutes;
    return (diffMinutes / 60).toStringAsFixed(1);
  }

  void _showCheckInOutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Chấm công'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Chọn nhân viên để chấm công:'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Nhân viên',
                  border: OutlineInputBorder(),
                ),
                items: _attendanceList.map((a) {
                  return DropdownMenuItem<String>(
                    value: a['name'] as String,
                    child: Text(a['name'] as String),
                  );
                }).toList(),
                onChanged: (value) {},
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã chấm công thành công'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              child: const Text('Check-in'),
            ),
          ],
        );
      },
    );
  }

  void _showCheckOutConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xác nhận'),
          content:
              Text('Xác nhận check-out cho ${_attendanceList[index]['name']}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _attendanceList[index]['checkOut'] =
                      TimeOfDay.now().format(context);
                  _attendanceList[index]['status'] = 'completed';
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã check-out thành công'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
              child: const Text('Check-out'),
            ),
          ],
        );
      },
    );
  }
}
