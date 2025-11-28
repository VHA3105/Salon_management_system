import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'appointment.dart';
import 'appointment_detail.dart';
import 'appointment_provider.dart';
import 'models/appointment_model.dart';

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
  int _selectedDayIndex = 3;
  int _selectedViewIndex = 0;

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

  @override
  void initState() {
    super.initState();
    // Load data từ API khi init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProvider>().loadAppointments();
    });
  }

  List<Appointment> get _filteredAppointments {
    final provider = context.read<AppointmentProvider>();

    if (provider.appointments.isEmpty) {
      return [];
    }

    return provider.appointments.where((appointment) {
      // Áp dụng filters (có thể customize sau)
      final matchesSpecialist = _selectedSpecialist == 'All Specialists';
      final matchesRoom = _selectedRoom == 'All Rooms';
      final matchesService = _selectedService == 'All Services';

      return matchesSpecialist && matchesRoom && matchesService;
    }).toList();
  }

  void _navigateToAppointmentDetailDirect(Appointment appointment) {
    Navigator.pushNamed(
      context,
      '/appointment-detail',
      arguments: {
        'appointmentId': appointment.id,
      },
    );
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

    final durationMinutes = int.parse(duration.split(' ')[0]);
    final totalMinutes = hour * 60 + minutes + durationMinutes;
    final newHour = (totalMinutes ~/ 60) % 24;
    final newMinutes = totalMinutes % 60;

    return '${newHour.toString().padLeft(2, '0')}:${newMinutes.toString().padLeft(2, '0')}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.blue;
      case 'checked-in':
        return Colors.orange;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'canceled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  String _formatDate(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateTime;
    }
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
      body: Consumer<AppointmentProvider>(
        builder: (context, provider, child) {
          // Hiển thị loading/error states
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(
                    'Lỗi tải dữ liệu',
                    style: AppTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: AppTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Thử lại',
                    onPressed: () => provider.loadAppointments(),
                    width: 120,
                  ),
                ],
              ),
            );
          }

          return Column(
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
                    _buildFilterChip('All Specialists', _selectedSpecialist,
                        () {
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
                    ? _buildEmptyState(provider.appointments.isEmpty)
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        children: _filteredAppointments
                            .map((appointment) => Column(
                                  children: [
                                    _buildAppointmentCard(appointment),
                                    const SizedBox(height: 12),
                                  ],
                                ))
                            .toList(),
                      ),
              ),
            ],
          );
        },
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

  Widget _buildAppointmentCard(Appointment appointment) {
    return GestureDetector(
      onTap: () {
        _navigateToAppointmentDetailDirect(appointment);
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
                color: _getStatusColor(appointment.status),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8), // GIẢM KHOẢNG CÁCH
            Expanded(
              // QUAN TRỌNG: DÙNG EXPANDED
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatTime(appointment.startTime),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14, // GIẢM FONT SIZE
                        ),
                      ),
                      const SizedBox(width: 6), // GIẢM KHOẢNG CÁCH
                      StatusBadgee(status: appointment.status),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.more_horiz,
                          color: Colors.grey,
                          size: 18, // GIẢM ICON SIZE
                        ),
                        padding: EdgeInsets.zero, // GIẢM PADDING
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: () {
                          _showAppointmentOptions(appointment);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRow(
                      'Khách hàng:',
                      appointment.customerName ??
                          "Customer ${appointment.customerId}"),
                  _buildInfoRow(
                      'Dịch vụ:',
                      appointment.serviceName ??
                          "Service ${appointment.serviceId}"),
                  _buildInfoRow('Phòng:', 'Room ${appointment.resourceId}'),
                  if (appointment.ktvName != null)
                    _buildInfoRow('Chuyên viên:', appointment.ktvName!),
                  _buildInfoRow('Ngày:', _formatDate(appointment.startTime)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// THÊM HELPER METHOD ĐỂ HIỂN THỊ THÔNG TIN GỌN GÀNG
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12, // GIẢM FONT SIZE
          ),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool noDataFromApi) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            noDataFromApi ? Icons.calendar_today : Icons.filter_list,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            noDataFromApi ? 'Không có lịch hẹn nào' : 'Không tìm thấy kết quả',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            noDataFromApi
                ? 'Hãy tạo lịch hẹn mới để bắt đầu'
                : 'Thử thay đổi bộ lọc để xem kết quả',
            style: TextStyle(color: Colors.grey[400], fontSize: 14),
          ),
          const SizedBox(height: 24),
          if (noDataFromApi)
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

  void _showAppointmentOptions(Appointment appointment) {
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
                  _navigateToAppointmentDetailDirect(appointment);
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

  void _showCancelConfirmation(Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy lịch hẹn'),
        content: Text(
          'Bạn có chắc muốn hủy lịch hẹn của ${appointment.customerName ?? "khách hàng"}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<AppointmentProvider>();
              provider.cancel(appointment.id);
              Navigator.pop(context);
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
