import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'appointment.dart';
import 'appointment_detail.dart';

class StatusBadgee extends StatelessWidget {
  final String status;

  const StatusBadgee({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case AppConstants.statusConfirmed:
        color = Colors.blue;
        text = 'Đã xác nhận';
        break;
      case AppConstants.statusCheckedIn:
        color = Colors.orange;
        text = 'Đã check-in';
        break;
      case AppConstants.statusInProgress:
        color = Colors.purple;
        text = 'Đang thực hiện';
        break;
      case AppConstants.statusCompleted:
        color = Colors.green;
        text = 'Đã hoàn thành';
        break;
      case AppConstants.statusCancelled:
        color = Colors.red;
        text = 'Đã hủy';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const CustomCard({super.key, required this.child, this.margin, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(0),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class CustomButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isOutlined;
  final double? width;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    this.icon,
    required this.onPressed,
    this.isOutlined = false,
    this.width,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isOutlined
              ? Colors.transparent
              : backgroundColor ?? Theme.of(context).primaryColor,
          foregroundColor:
              isOutlined ? Theme.of(context).primaryColor : Colors.white,
          side: isOutlined
              ? BorderSide(color: Theme.of(context).primaryColor)
              : null,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingCalendarScreen extends StatefulWidget {
  const BookingCalendarScreen({super.key});

  @override
  _BookingCalendarScreenState createState() => _BookingCalendarScreenState();
}

class _BookingCalendarScreenState extends State<BookingCalendarScreen> {
  int _selectedDayIndex = 3; // Mặc định chọn Thứ 5 (index 3)
  int _selectedViewIndex = 0; // 0: Calendar View, 1: Day View

  // Mock data for appointments
  final List<Map<String, dynamic>> _appointments = [
    {
      'id': 'APT001',
      'time': '08:00',
      'guest': 'John Doe',
      'service': 'Haircut & Styling',
      'room': 'Room B',
      'specialist': null,
      'color': Colors.deepPurple,
      'status': AppConstants.statusConfirmed,
      'duration': '90 phút',
      'price': '\$45.00',
      'customerPhone': '(239) 555-0108',
      'customerEmail': 'john.doe@email.com',
      'notes': 'Khách hàng yêu cầu chuyên viên có kinh nghiệm.',
    },
    {
      'id': 'APT002',
      'time': '09:00',
      'guest': 'Jane Smith',
      'service': 'Hair Coloring',
      'room': 'Room A',
      'specialist': 'Ms Sarah',
      'color': Colors.green,
      'status': AppConstants.statusInProgress,
      'duration': '120 phút',
      'price': '\$85.00',
      'customerPhone': '(239) 555-0109',
      'customerEmail': 'jane.smith@email.com',
      'notes': 'Khách hàng muốn tóc màu nâu hạt dẻ.',
    },
    {
      'id': 'APT003',
      'time': '10:00',
      'guest': 'Mike Johnson',
      'service': 'Hair Treatment',
      'room': 'Room C',
      'specialist': 'Mr David',
      'color': Colors.blue,
      'status': AppConstants.statusCheckedIn,
      'duration': '60 phút',
      'price': '\$35.00',
      'customerPhone': '(239) 555-0110',
      'customerEmail': 'mike.johnson@email.com',
      'notes': 'Điều trị tóc hư tổn.',
    },
    {
      'id': 'APT004',
      'time': '14:00',
      'guest': 'Sarah Wilson',
      'service': 'Manicure & Pedicure',
      'room': 'Room VIP',
      'specialist': 'Ms Emily',
      'color': Colors.orange,
      'status': AppConstants.statusCompleted,
      'duration': '90 phút',
      'price': '\$65.00',
      'customerPhone': '(239) 555-0111',
      'customerEmail': 'sarah.wilson@email.com',
      'notes': 'Khách hàng thân thiết.',
    },
    {
      'id': 'APT005',
      'time': '16:00',
      'guest': 'Robert Brown',
      'service': 'Beard Trim',
      'room': 'Room B',
      'specialist': null,
      'color': Colors.deepPurple,
      'status': AppConstants.statusConfirmed,
      'duration': '30 phút',
      'price': '\$25.00',
      'customerPhone': '(239) 555-0112',
      'customerEmail': 'robert.brown@email.com',
      'notes': 'Cắt tỉa râu đơn giản.',
    },
  ];

  // Filter options
  String _selectedSpecialist = 'All Specialists';
  String _selectedRoom = 'All Rooms';
  String _selectedService = 'All Services';

  final List<String> _specialists = [
    'All Specialists',
    'Ms Sarah',
    'Mr David',
    'Ms Emily',
    'Mr James',
  ];

  final List<String> _rooms = [
    'All Rooms',
    'Room A',
    'Room B',
    'Room C',
    'Room VIP',
  ];

  final List<String> _services = [
    'All Services',
    'Haircut & Styling',
    'Hair Coloring',
    'Hair Treatment',
    'Manicure & Pedicure',
    'Beard Trim',
  ];

  void _navigateToAppointmentDetail(Map<String, dynamic> appointmentData) {
    // Tạo một ID số từ ID string (ví dụ: "APT001" -> 1)
    final appointmentId = _extractIdFromString(appointmentData['id']);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AppointmentDetailScreen(appointmentId: appointmentId),
      ),
    );
  }

  int _extractIdFromString(String idString) {
    try {
      // Xử lý các định dạng ID khác nhau
      if (idString.startsWith('APT')) {
        return int.parse(idString.substring(3));
      } else if (idString.startsWith('#')) {
        return int.parse(idString.substring(1));
      } else {
        return int.parse(idString);
      }
    } catch (e) {
      // Trả về ID mặc định nếu không parse được
      return 1;
    }
  }

  void _navigateToCreateAppointment() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AppointmentScreen()),
    );
  }

  String _calculateEndTime(String startTime, String duration) {
    final timeParts = startTime.split(':');
    final hour = int.parse(timeParts[0]);
    final minutes = int.parse(timeParts[1]);

    // Parse duration (e.g., "90 phút" -> 90 minutes)
    final durationMinutes = int.parse(duration.split(' ')[0]);

    final totalMinutes = hour * 60 + minutes + durationMinutes;
    final newHour = (totalMinutes ~/ 60) % 24;
    final newMinutes = totalMinutes % 60;

    return '${newHour.toString().padLeft(2, '0')}:${newMinutes.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> get _filteredAppointments {
    return _appointments.where((appointment) {
      final matchesSpecialist = _selectedSpecialist == 'All Specialists' ||
          appointment['specialist'] == _selectedSpecialist;
      final matchesRoom =
          _selectedRoom == 'All Rooms' || appointment['room'] == _selectedRoom;
      final matchesService = _selectedService == 'All Services' ||
          appointment['service'] == _selectedService;

      return matchesSpecialist && matchesRoom && matchesService;
    }).toList();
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
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Booking Calendar',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: _showSearchDialog,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // View Toggle
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.deepPurple[100],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedViewIndex = 0;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedViewIndex == 0
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            'Calendar View',
                            style: TextStyle(
                              color: _selectedViewIndex == 0
                                  ? Colors.white
                                  : Colors.deepPurple[800],
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedViewIndex = 1;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedViewIndex == 1
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            'Day View',
                            style: TextStyle(
                              color: _selectedViewIndex == 1
                                  ? Colors.white
                                  : Colors.deepPurple[800],
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                _buildFilterChip('All Specialists', _selectedSpecialist, () {
                  _showSpecialistFilter();
                }),
                const SizedBox(width: 8),
                _buildFilterChip('All Rooms', _selectedRoom, () {
                  _showRoomFilter();
                }),
                const SizedBox(width: 8),
                _buildFilterChip('All Services', _selectedService, () {
                  _showServiceFilter();
                }),
              ],
            ),
          ),

          // Week Days
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
                final dates = [12, 13, 14, 15, 16, 17, 18];
                bool isSelected = index == _selectedDayIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDayIndex = index;
                    });
                  },
                  child: Container(
                    width: 45,
                    height: 65,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? null
                          : Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          days[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${dates[index]}',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 16),

          // Appointments List
          Expanded(
            child: _filteredAppointments.isEmpty
                ? _buildEmptyState()
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    children: _filteredAppointments
                        .map(
                          (appointment) => Column(
                            children: [
                              _buildAppointmentCard(appointment),
                              const SizedBox(height: 12),
                            ],
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),

      // Create Appointment Button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        width: double.infinity,
        child: CustomButton(
          text: 'Create new appointment',
          icon: Icons.add,
          onPressed: _navigateToCreateAppointment,
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String text,
    String selectedValue,
    VoidCallback onTap,
  ) {
    final displayText = selectedValue == 'All Specialists' ||
            selectedValue == 'All Rooms' ||
            selectedValue == 'All Services'
        ? text
        : selectedValue;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  displayText,
                  style: TextStyle(
                    color: Colors.deepPurple[800],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final endTime = _calculateEndTime(
      appointment['time'],
      appointment['duration'],
    );

    return GestureDetector(
      onTap: () {
        _navigateToAppointmentDetail({
          'id': appointment['id'],
          'customerName': appointment['guest'],
          'customerPhone': appointment['customerPhone'],
          'customerEmail': appointment['customerEmail'],
          'service': appointment['service'],
          'technician': appointment['specialist'] ?? 'Chưa phân công',
          'room': appointment['room'],
          'date': '15/10/2025', // Ngày cố định cho demo
          'time': '${appointment['time']} - $endTime',
          'duration': appointment['duration'],
          'price': appointment['price'],
          'notes': appointment['notes'],
          'status': appointment['status'],
          'createdAt': '08/10/2025',
        });
      },
      child: CustomCard(
        margin: EdgeInsets.zero,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: appointment['color'],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        appointment['time'],
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadgee(status: appointment['status']),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.more_horiz,
                          color: Colors.grey,
                          size: 20,
                        ),
                        onPressed: () {
                          _showAppointmentOptions(appointment);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Khách hàng: ${appointment['guest']}',
                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  Text(
                    'Dịch vụ: ${appointment['service']}',
                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  Text(
                    'Phòng: ${appointment['room']}',
                    style: const TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  if (appointment['specialist'] != null)
                    Text(
                      'Chuyên viên: ${appointment['specialist']}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                  Text(
                    'Thời lượng: ${appointment['duration']}',
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Không có lịch hẹn nào',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy tạo lịch hẹn mới để bắt đầu',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Tạo lịch hẹn đầu tiên',
            icon: Icons.add,
            width: 200,
            onPressed: _navigateToCreateAppointment,
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tìm kiếm lịch hẹn'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Nhập tên khách hàng, dịch vụ...',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            // Implement search functionality
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement search
            },
            child: const Text('Tìm kiếm'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bộ lọc nâng cao',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildFilterOption(
                'Chuyên viên',
                _selectedSpecialist,
                _showSpecialistFilter,
              ),
              _buildFilterOption('Phòng', _selectedRoom, _showRoomFilter),
              _buildFilterOption(
                'Dịch vụ',
                _selectedService,
                _showServiceFilter,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Đặt lại',
                      isOutlined: true,
                      onPressed: () {
                        setState(() {
                          _selectedSpecialist = 'All Specialists';
                          _selectedRoom = 'All Rooms';
                          _selectedService = 'All Services';
                        });
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Áp dụng',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String title, String value, VoidCallback onTap) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showSpecialistFilter() {
    _showSelectionDialog(
      'Chọn chuyên viên',
      _specialists,
      _selectedSpecialist,
      (value) {
        setState(() {
          _selectedSpecialist = value;
        });
      },
    );
  }

  void _showRoomFilter() {
    _showSelectionDialog('Chọn phòng', _rooms, _selectedRoom, (value) {
      setState(() {
        _selectedRoom = value;
      });
    });
  }

  void _showServiceFilter() {
    _showSelectionDialog('Chọn dịch vụ', _services, _selectedService, (value) {
      setState(() {
        _selectedService = value;
      });
    });
  }

  void _showSelectionDialog(
    String title,
    List<String> options,
    String currentValue,
    ValueChanged<String> onSelected,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return RadioListTile<String>(
                title: Text(option),
                value: option,
                groupValue: currentValue,
                onChanged: (value) {
                  if (value != null) {
                    onSelected(value);
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showAppointmentOptions(Map<String, dynamic> appointment) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.visibility,
                  color: AppTheme.primaryColor,
                ),
                title: const Text('Xem chi tiết'),
                onTap: () {
                  Navigator.pop(context);
                  final endTime = _calculateEndTime(
                    appointment['time'],
                    appointment['duration'],
                  );
                  _navigateToAppointmentDetail({
                    'id': appointment['id'],
                    'customerName': appointment['guest'],
                    'customerPhone': appointment['customerPhone'],
                    'customerEmail': appointment['customerEmail'],
                    'service': appointment['service'],
                    'technician': appointment['specialist'] ?? 'Chưa phân công',
                    'room': appointment['room'],
                    'date': '15/10/2025',
                    'time': '${appointment['time']} - $endTime',
                    'duration': appointment['duration'],
                    'price': appointment['price'],
                    'notes': appointment['notes'],
                    'status': appointment['status'],
                    'createdAt': '08/10/2025',
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: AppTheme.primaryColor),
                title: const Text('Chỉnh sửa'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigate to edit screen
                },
              ),
              ListTile(
                leading: const Icon(Icons.phone, color: AppTheme.primaryColor),
                title: const Text('Gọi điện'),
                onTap: () {
                  Navigator.pop(context);
                  // Call customer
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: AppTheme.errorColor),
                title: const Text('Hủy lịch hẹn'),
                onTap: () {
                  Navigator.pop(context);
                  _showCancelConfirmation(appointment);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCancelConfirmation(Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy lịch hẹn'),
        content: Text(
          'Bạn có chắc muốn hủy lịch hẹn của ${appointment['guest']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _appointments.removeWhere((a) => a['id'] == appointment['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã hủy lịch hẹn'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Hủy lịch'),
          ),
        ],
      ),
    );
  }
}
