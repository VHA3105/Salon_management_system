import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'appointment_detail.dart';
import 'appointment_provider.dart';
import 'appointment_utils.dart';
import '../appointments/models/appointment_model.dart';

class AppointmentListScreen extends StatelessWidget {
  const AppointmentListScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppointmentProvider>(context);
    final list = provider.appointments;

    print('=== DEBUG APPOINTMENT STATUS ===');
    for (var appt in list) {
      print('Appointment ${appt.id}: ${appt.status}');
      print('-> Status color: ${AppointmentUtils.getStatusColor(appt.status)}');
      print('-> Status text: ${AppointmentUtils.getStatusText(appt.status)}');
    }
    print('===============================');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản Lý Lịch Hẹn"),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              provider.createMockAppointment();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Đã tạo lịch hẹn mới."),
                  backgroundColor: Colors.green,
                ),
              );
            },
            tooltip: "Tạo lịch hẹn mới",
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              provider.loadMockAppointments();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Đã tải dữ liệu mock"),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            tooltip: "Tải dữ liệu mock",
          ),
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: () {
              provider.loadAppointments();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Đã xóa tất cả dữ liệu"),
                  backgroundColor: Colors.red,
                ),
              );
            },
            tooltip: "Xóa dữ liệu",
          ),
          IconButton(
            icon: const Icon(Icons.clear_all, color: Colors.white),
            onPressed: () {
              provider.clearAppointments();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa tất cả lịch hẹn'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            tooltip: 'Xóa tất cả',
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Đang tải dữ liệu..."),
                ],
              ),
            )
          : list.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_today,
                          size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 20),
                      Text(
                        'Chưa có lịch hẹn nào',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Hãy tạo lịch hẹn đầu tiên của bạn',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton.icon(
                        onPressed: () {
                          provider.loadMockAppointments();
                        },
                        icon: const Icon(Icons.data_usage),
                        label: const Text('Tải Dữ Liệu Mẫu'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          provider.createMockAppointment();
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Tạo Lịch Hẹn Mới'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Thống kê nhanh - ĐÃ SỬA: Sử dụng hàm thống kê từ provider
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: Colors.grey[50],
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            'Tổng số',
                            list.length.toString(),
                            Icons.list,
                            Colors.blue,
                          ),
                          _buildStatItem(
                            'Chờ xác nhận',
                            provider
                                .getAppointmentCountByStatus('pending')
                                .toString(),
                            Icons.pending,
                            Colors.orange,
                          ),
                          _buildStatItem(
                            'Đang thực hiện',
                            provider
                                .getAppointmentCountByStatus('in_progress')
                                .toString(),
                            Icons.play_arrow,
                            Colors.purple,
                          ),
                          _buildStatItem(
                            'Hoàn thành',
                            provider
                                .getAppointmentCountByStatus('completed')
                                .toString(),
                            Icons.check_circle,
                            Colors.green,
                          ),
                        ],
                      ),
                    ),
                    // Danh sách appointments
                    Expanded(
                      child: ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final appointment = list[index];
                          return _buildAppointmentCard(
                              appointment, provider, context);
                        },
                      ),
                    ),
                  ],
                ),
    );
  }

  // Widget hiển thị thống kê
  Widget _buildStatItem(
      String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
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
          title,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // Widget card hiển thị appointment - ĐÃ TỐI ƯU
  Widget _buildAppointmentCard(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    final statusText = AppointmentUtils.getStatusText(appointment.status);
    final statusColor = AppointmentUtils.getStatusColor(appointment.status);
    final statusBackgroundColor =
        AppointmentUtils.getStatusBackgroundColor(appointment.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                AppointmentDetailScreen(appointmentId: appointment.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Indicator màu trạng thái
              Container(
                width: 4,
                height: 60,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              // Nội dung
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            appointment.customerName ?? 'Khách hàng',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildActionButton(
                            appointment, provider, context), // ✅ THÊM CONTEXT
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${appointment.serviceName} • ${_formatPrice(appointment.servicePrice)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'KTV: ${appointment.ktvName ?? "Chưa xác định"}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDateTime(appointment.startTime),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 6),
                    // Badge trạng thái
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor, width: 1),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Nút hành động theo trạng thái - ĐÃ SỬA LỖI CONTEXT
  Widget _buildActionButton(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    // ✅ THÊM CONTEXT PARAMETER
    final status = appointment.status.toLowerCase();

    switch (status) {
      case 'pending':
      case 'chờ_xác_nhận':
        return IconButton(
          icon: const Icon(Icons.check, color: Colors.green, size: 20),
          onPressed: () {
            _confirmAppointment(
                appointment, provider, context); // ✅ TRUYỀN CONTEXT
          },
          tooltip: 'Xác nhận',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        );

      case 'confirmed':
      case 'đã_xác_nhận':
        return IconButton(
          icon: const Icon(Icons.play_arrow, color: Colors.blue, size: 20),
          onPressed: () {
            _startAppointment(
                appointment, provider, context); // ✅ TRUYỀN CONTEXT
          },
          tooltip: 'Bắt đầu',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        );

      case 'in_progress':
      case 'đang_thực_hiện':
        return IconButton(
          icon: const Icon(Icons.stop, color: Colors.orange, size: 20),
          onPressed: () {
            _completeAppointment(
                appointment, provider, context); // ✅ TRUYỀN CONTEXT
          },
          tooltip: 'Kết thúc',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        );

      case 'completed':
      case 'hoàn_thành':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.replay, color: Colors.blue, size: 18),
              onPressed: () {
                _resetAppointment(
                    appointment, provider, context); // ✅ TRUYỀN CONTEXT
              },
              tooltip: 'Đặt lại',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 18),
              onPressed: () {
                _deleteAppointment(appointment, provider, context);
              },
              tooltip: 'Xóa',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        );

      case 'cancelled':
      case 'đã_hủy':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.replay, color: Colors.blue, size: 18),
              onPressed: () {
                _resetAppointment(
                    appointment, provider, context); // ✅ TRUYỀN CONTEXT
              },
              tooltip: 'Đặt lại',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red, size: 18),
              onPressed: () {
                _deleteAppointment(appointment, provider, context);
              },
              tooltip: 'Xóa',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        );

      default:
        return IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
          onPressed: () {
            _showAppointmentOptions(appointment, provider, context);
          },
          tooltip: 'Tùy chọn',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        );
    }
  }

  // ✅ CÁC HÀM XỬ LÝ SỰ KIỆN - ĐÃ SỬA LỖI CONTEXT
  void _confirmAppointment(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    provider.updateAppointmentStatus(appointment.id, 'đã_xác_nhận');
    ScaffoldMessenger.of(context).showSnackBar(
      // ✅ SỬA: DÙNG CONTEXT TRUYỀN VÀO
      const SnackBar(
        content: Text('Đã xác nhận lịch hẹn'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _startAppointment(Appointment appointment, AppointmentProvider provider,
      BuildContext context) {
    provider.updateAppointmentStatus(appointment.id, 'Đang thực hiện');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã bắt đầu lịch hẹn.'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _completeAppointment(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    provider.updateAppointmentStatus(appointment.id, 'Hoàn thành');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã hoàn thành lịch hẹn.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _resetAppointment(Appointment appointment, AppointmentProvider provider,
      BuildContext context) {
    provider.updateAppointmentStatus(appointment.id, 'Chờ xác nhận ');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đặt lại lịch hẹn.'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _deleteAppointment(Appointment appointment, AppointmentProvider provider,
      BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa lịch hẹn'),
        content: const Text('Bạn có chắc muốn xóa lịch hẹn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteMockAppointment(appointment.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa lịch hẹn'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showAppointmentOptions(Appointment appointment,
      AppointmentProvider provider, BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Chỉnh sửa'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to edit screen
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_copy, color: Colors.orange),
              title: const Text('Sao chép'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Copy appointment
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: Colors.green),
              title: const Text('Chia sẻ'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Share appointment
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Xóa', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _deleteAppointment(appointment, provider, context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Định dạng thời gian - ĐÃ CẢI THIỆN
  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final appointmentDate =
          DateTime(dateTime.year, dateTime.month, dateTime.day);

      String dateText;
      if (appointmentDate == today) {
        dateText = 'Hôm nay';
      } else if (appointmentDate == today.add(const Duration(days: 1))) {
        dateText = 'Ngày mai';
      } else if (appointmentDate == today.subtract(const Duration(days: 1))) {
        dateText = 'Hôm qua';
      } else {
        dateText = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }

      return '$dateText • ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeString;
    }
  }

  // Định dạng giá tiền
  String _formatPrice(double? price) {
    if (price == null) return '0đ';
    return '${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}đ';
  }
}
