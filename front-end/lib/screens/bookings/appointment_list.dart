import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/common_widgets.dart';
import 'appointment_detail.dart'; // IMPORT QUAN TRỌNG

class AppointmentListScreen extends StatefulWidget {
  const AppointmentListScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  final List<Map<String, dynamic>> _appointments = [
    {
      'id': 'APT001',
      'customerName': 'John Doe',
      'customerPhone': '(239) 555-0108',
      'service': 'Haircut & Styling',
      'technician': 'Ms. Sarah',
      'room': 'Room B',
      'date': '15/10/2025',
      'time': '08:00 - 09:30',
      'status': AppConstants.statusConfirmed,
      'duration': '90 phút',
    },
    {
      'id': 'APT002',
      'customerName': 'Jane Smith',
      'customerPhone': '(239) 555-0109',
      'service': 'Hair Coloring',
      'technician': 'Mr. David',
      'room': 'Room A',
      'date': '15/10/2025',
      'time': '10:00 - 11:30',
      'status': AppConstants.statusCheckedIn,
      'duration': '90 phút',
    },
    {
      'id': 'APT003',
      'customerName': 'Mike Johnson',
      'customerPhone': '(239) 555-0110',
      'service': 'Hair Treatment',
      'technician': 'Ms. Sarah',
      'room': 'Room C',
      'date': '15/10/2025',
      'time': '14:00 - 15:00',
      'status': AppConstants.statusCompleted,
      'duration': '60 phút',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách lịch hẹn'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _appointments.length,
        itemBuilder: (context, index) {
          final appointment = _appointments[index];
          return Column(
            children: [
              ListItemCard(
                title: appointment['customerName'],
                subtitle: '${appointment['service']} • ${appointment['time']}',
                leading: CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(AppConstants.defaultAvatar),
                ),
                trailing: StatusBadge(status: appointment['status']),
                accentColor: _getStatusColor(appointment['status']),
                onTap: () {
                  // QUAN TRỌNG: Navigation phải được đặt trong onTap
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppointmentDetailScreen(
                        appointmentData: appointment, // Truyền toàn bộ dữ liệu
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusConfirmed:
        return Colors.blue;
      case AppConstants.statusCheckedIn:
        return Colors.orange;
      case AppConstants.statusInProgress:
        return Colors.purple;
      case AppConstants.statusCompleted:
        return Colors.green;
      case AppConstants.statusCancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
