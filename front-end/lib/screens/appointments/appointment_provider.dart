import 'package:flutter/material.dart';
import 'models/appointment_model.dart';
import '../Notifications/services/notification_service.dart';
import '../Notifications/models/notification_model.dart';
import 'appointment_service.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  final AppointmentService _appointmentService = AppointmentService();
  bool _isLoading = false;
  String? _error;

  // Thêm biến này để lưu lịch sử thay đổi status
  final List<Map<String, dynamic>> _statusHistory = [];

  List<Appointment> get appointments => List.unmodifiable(_appointments);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Status update methods
  void checkIn(int id) => updateAppointmentStatus(id, 'in_progress');
  void checkOut(int id) => updateAppointmentStatus(id, 'completed');
  void confirm(int id) => updateAppointmentStatus(id, 'confirmed');
  void cancel(int id) => updateAppointmentStatus(id, 'cancelled');

  // Mock data management
  void loadMockAppointments() {
    _setLoading(true);
    _error = null;

    try {
      final now = DateTime.now();
      _appointments = [
        _createMockAppointment(
          id: 1,
          startTime: now.add(const Duration(hours: 1)),
          status: 'pending',
          serviceName: 'Massage Thư Giãn',
          customerName: 'Nguyễn Văn A',
          notes: 'Khách hàng mới, cần tư vấn kỹ',
        ),
        _createMockAppointment(
          id: 2,
          startTime: now.add(const Duration(hours: 3)),
          status: 'in_progress',
          serviceName: 'Massage Trị Liệu',
          customerName: 'Lê Văn C',
          checkInTime: now,
          notes: 'Khách hàng VIP, ưu tiên phục vụ',
        ),
        _createMockAppointment(
          id: 3,
          startTime: now.subtract(const Duration(hours: 2)),
          status: 'completed',
          serviceName: 'Massage Chân',
          customerName: 'Phan Văn E',
          checkInTime: now.subtract(const Duration(hours: 2)),
          checkOutTime: now.subtract(const Duration(hours: 1)),
        ),
        _createMockAppointment(
          id: 4,
          startTime: now.add(const Duration(days: 1)),
          status: 'confirmed',
          serviceName: 'Massage Body',
          customerName: 'Hoàng Thị F',
          notes: 'Đã xác nhận qua điện thoại, đến đúng giờ',
        ),
        _createMockAppointment(
          id: 5,
          startTime: now.subtract(const Duration(days: 1)),
          status: 'cancelled',
          serviceName: 'Massage Đầu',
          customerName: 'Võ Văn H',
        ),
      ];
      notifyListeners();
    } catch (e) {
      _error = 'Lỗi tạo mock data: $e';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Appointment _createMockAppointment({
    required int id,
    required DateTime startTime,
    required String status,
    required String serviceName,
    required String customerName,
    String notes = '',
    DateTime? checkInTime,
    DateTime? checkOutTime,
  }) {
    final servicePrices = {
      'Massage Thư Giãn': 250000.0,
      'Massage Trị Liệu': 350000.0,
      'Massage Chân': 200000.0,
      'Massage Body': 400000.0,
      'Massage Đầu': 150000.0,
    };

    return Appointment(
      id: id,
      startTime: startTime.toIso8601String(),
      endTime: startTime.add(const Duration(hours: 1)).toIso8601String(),
      checkInTime: checkInTime?.toIso8601String() ?? '',
      checkOutTime: checkOutTime?.toIso8601String() ?? '',
      serviceId: id,
      customerId: id,
      ktvId: (id % 3) + 1,
      resourceId: (id % 3) + 1,
      status: status,
      notes: notes,
      serviceName: serviceName,
      servicePrice: servicePrices[serviceName] ?? 300000.0,
      customerName: customerName,
      ktvName: _getKtvName((id % 3) + 1),
    );
  }

  String _getKtvName(int ktvId) {
    const ktvs = {
      1: 'Trần Thị B',
      2: 'Phạm Thị D',
      3: 'Nguyễn Văn G',
    };
    return ktvs[ktvId] ?? 'KTV $ktvId';
  }

  void createMockAppointment() {
    final newId = _appointments.isEmpty
        ? 1
        : _appointments.map((a) => a.id).reduce((a, b) => a > b ? a : b) + 1;

    final newAppointment = _createMockAppointment(
      id: newId,
      startTime: DateTime.now().add(Duration(hours: _appointments.length + 1)),
      status: 'pending',
      serviceName: 'Dịch Vụ Mới $newId',
      customerName: 'Khách Hàng Mới $newId',
      notes: 'Lịch hẹn mới được tạo',
    );

    _appointments.add(newAppointment);
    notifyListeners();
  }

  void updateAppointmentStatus(int id, String newStatus) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index == -1) return;

    final now = DateTime.now();
    final nowString = now.toIso8601String();
    final appointment = _appointments[index];
    final oldStatus = appointment.status;

    var updatedAppointment = appointment.copyWith(status: newStatus);

    // Update timestamps based on status transitions
    switch (newStatus) {
      case 'confirmed':
        // Khi xác nhận lịch hẹn
        if (oldStatus == 'pending') {
          // Có thể gửi email/SMS xác nhận ở đây
        }
        break;

      case 'checked_in':
        // Khách đã đến - cập nhật checkInTime
        if (appointment.checkInTime.isEmpty) {
          updatedAppointment =
              updatedAppointment.copyWith(checkInTime: nowString);
        }
        break;

      case 'in_progress':
        // Bắt đầu dịch vụ
        // Nếu chưa có checkInTime, cập nhật luôn (trường hợp skip checked_in)
        if (appointment.checkInTime.isEmpty) {
          updatedAppointment =
              updatedAppointment.copyWith(checkInTime: nowString);
        }
        break;

      case 'completed':
        // Hoàn thành dịch vụ
        if (appointment.checkOutTime.isEmpty) {
          updatedAppointment = updatedAppointment.copyWith(
            checkOutTime: nowString,
            endTime: nowString, // Cập nhật endTime thực tế
          );
        }
        break;

      case 'cancelled':
        // Hủy lịch hẹn
        final formattedTime = DateFormat('dd/MM/yyyy HH:mm').format(now);
        updatedAppointment = updatedAppointment.copyWith(
          notes: '${appointment.notes ?? ""}\n\nĐã hủy lúc: $formattedTime',
        );
        break;
    }

    _appointments[index] = updatedAppointment;
    notifyListeners();

    // Log thay đổi status
    _logStatusChange(id, oldStatus, newStatus, now);

    // Push notification for local status changes
    try {
      String notifId =
          '${newStatus}_${id}_${DateTime.now().millisecondsSinceEpoch}';
      String title = '';
      IconData icon = Icons.info_outlined;
      Color color = Colors.blue;
      NotificationType type = NotificationType.system;

      switch (newStatus) {
        case 'confirmed':
          title = 'Lịch hẹn đã được xác nhận';
          icon = Icons.calendar_today;
          color = Colors.blue;
          type = NotificationType.booking;
          break;
        case 'checked_in':
        case 'in_progress':
          title = 'Check-in thành công';
          icon = Icons.login;
          color = Colors.green;
          type = NotificationType.checkin;
          break;
        case 'completed':
          title = 'Lịch hẹn hoàn thành';
          icon = Icons.check_circle;
          color = Colors.orange;
          type = NotificationType.service;
          break;
        case 'cancelled':
          title = 'Lịch hẹn đã bị hủy';
          icon = Icons.warning_outlined;
          color = Colors.red;
          type = NotificationType.alert;
          break;
        default:
          title = 'Có cập nhật lịch hẹn';
          icon = Icons.info_outlined;
          color = Colors.blue;
          type = NotificationType.system;
      }

      final updated = _appointments[index];
      NotificationService.instance.addNotification(
        NotificationModel(
          id: notifId,
          title: title,
          subtitle: '${updated.customerName} - ${updated.serviceName}',
          icon: icon,
          color: color,
          timestamp: DateTime.now(),
          type: type,
          isRead: false,
          metadata: {
            'appointmentId': updated.id,
            'oldStatus': oldStatus,
            'newStatus': newStatus
          },
        ),
      );
    } catch (e) {
      debugPrint('Failed to add status-change notification: $e');
    }
  }

  void _logStatusChange(
      int id, String oldStatus, String newStatus, DateTime timestamp) {
    print('Appointment $id: $oldStatus -> $newStatus at $timestamp');

    // Lưu vào history
    _statusHistory.add({
      'appointmentId': id,
      'oldStatus': oldStatus,
      'newStatus': newStatus,
      'timestamp': timestamp.toIso8601String(),
      'formattedTime': DateFormat('dd/MM/yyyy HH:mm:ss').format(timestamp),
    });

    // Giới hạn lịch sử để tránh memory leak
    if (_statusHistory.length > 1000) {
      _statusHistory.removeAt(0);
    }
  }

  // Thêm hàm để lấy lịch sử status changes của một appointment
  List<Map<String, dynamic>> getStatusHistoryForAppointment(int appointmentId) {
    return _statusHistory
        .where((entry) => entry['appointmentId'] == appointmentId)
        .toList()
        .reversed
        .toList(); // Mới nhất lên đầu
  }

  // Thêm hàm để xóa lịch sử của một appointment
  void clearStatusHistoryForAppointment(int appointmentId) {
    _statusHistory
        .removeWhere((entry) => entry['appointmentId'] == appointmentId);
  }

  void deleteMockAppointment(int id) {
    _appointments.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void updateMockNotes(int id, String notes) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(notes: notes);
      notifyListeners();
    }
  }

  // Thêm hàm updateAppointment để chỉnh sửa thông tin lịch hẹn
  void updateAppointmentDetails(Appointment updatedAppointment) {
    final index =
        _appointments.indexWhere((a) => a.id == updatedAppointment.id);
    if (index != -1) {
      _appointments[index] = updatedAppointment;
      notifyListeners();
    }
  }

  // Filter methods
  List<Appointment> getAppointmentsByStatus(String status) {
    return _appointments.where((a) => a.status == status).toList();
  }

  List<Appointment> getAppointmentsByDate(DateTime date) {
    return _appointments.where((a) {
      final appointmentDate = DateTime.parse(a.startTime);
      return _isSameDay(appointmentDate, date);
    }).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Appointment? getAppointmentById(int id) {
    try {
      return _appointments.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearAppointments() {
    _appointments.clear();
    notifyListeners();
  }

  // API methods
  Future<void> loadAppointments() async {
    await _performApiOperation(() async {
      _appointments = await _appointmentService.getAllAppointments();
    });
  }

  Future<void> createAppointment(CreateAppointmentDto dto) async {
    await _performApiOperation(() async {
      final newAppointment = await _appointmentService.createAppointment(dto);
      _appointments.add(newAppointment);
      // Add a notification for the newly created booking so dashboard/profile update
      try {
        NotificationService.instance.addNotification(
          NotificationModel(
            id: 'booking_${newAppointment.id}',
            title: 'Lịch hẹn mới',
            subtitle:
                '${newAppointment.customerName} - ${newAppointment.serviceName}',
            icon: Icons.calendar_today,
            color: Colors.blue,
            timestamp: DateTime.now(),
            type: NotificationType.booking,
            isRead: false,
            metadata: {'appointmentId': newAppointment.id},
          ),
        );
      } catch (e) {
        // Non-fatal: if notification fails for any reason, keep creating appointment
        debugPrint('Failed to add notification for booking: $e');
      }
    });
  }

  Future<void> confirmAppointment(int id) async {
    final updatedAppointment = await _updateAppointmentViaApi(
        id, _appointmentService.confirmAppointment);

    // Push notification for confirmation
    try {
      NotificationService.instance.addNotification(
        NotificationModel(
          id: 'booking_confirmed_${updatedAppointment.id}_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Lịch hẹn đã được xác nhận',
          subtitle:
              '${updatedAppointment.customerName} - ${updatedAppointment.serviceName}',
          icon: Icons.calendar_today,
          color: Colors.blue,
          timestamp: DateTime.now(),
          type: NotificationType.booking,
          isRead: false,
          metadata: {'appointmentId': updatedAppointment.id},
        ),
      );
    } catch (e) {
      debugPrint('Failed to add confirmation notification: $e');
    }
  }

  Future<void> checkInAppointment(int id) async {
    await _performApiOperation(() async {
      final checkInTime = DateTime.now().toIso8601String();
      final updatedAppointment =
          await _appointmentService.checkinAppointment(id, checkInTime);
      _updateAppointmentInList(updatedAppointment);

      // Push notification for check-in
      try {
        NotificationService.instance.addNotification(
          NotificationModel(
            id: 'checkin_${updatedAppointment.id}_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Check-in thành công',
            subtitle:
                '${updatedAppointment.customerName} - ${updatedAppointment.serviceName}',
            icon: Icons.login,
            color: Colors.green,
            timestamp: DateTime.now(),
            type: NotificationType.checkin,
            isRead: false,
            metadata: {'appointmentId': updatedAppointment.id},
          ),
        );
      } catch (e) {
        debugPrint('Failed to add check-in notification: $e');
      }
    });
  }

  Future<void> checkOutAppointment(int id) async {
    await _performApiOperation(() async {
      final checkOutTime = DateTime.now().toIso8601String();
      final updatedAppointment =
          await _appointmentService.checkoutAppointment(id, checkOutTime);
      _updateAppointmentInList(updatedAppointment);

      // Push notification for checkout/completion
      try {
        NotificationService.instance.addNotification(
          NotificationModel(
            id: 'checkout_${updatedAppointment.id}_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Lịch hẹn hoàn thành',
            subtitle:
                '${updatedAppointment.customerName} - ${updatedAppointment.serviceName}',
            icon: Icons.check_circle,
            color: Colors.orange,
            timestamp: DateTime.now(),
            type: NotificationType.service,
            isRead: false,
            metadata: {'appointmentId': updatedAppointment.id},
          ),
        );
      } catch (e) {
        debugPrint('Failed to add checkout notification: $e');
      }
    });
  }

  Future<void> cancelAppointment(int id) async {
    final updatedAppointment = await _updateAppointmentViaApi(
        id, _appointmentService.cancelAppointment);

    // Push notification for cancellation
    try {
      NotificationService.instance.addNotification(
        NotificationModel(
          id: 'cancel_${updatedAppointment.id}_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Lịch hẹn đã bị hủy',
          subtitle:
              '${updatedAppointment.customerName} - ${updatedAppointment.serviceName}',
          icon: Icons.warning_outlined,
          color: Colors.red,
          timestamp: DateTime.now(),
          type: NotificationType.alert,
          isRead: false,
          metadata: {'appointmentId': updatedAppointment.id},
        ),
      );
    } catch (e) {
      debugPrint('Failed to add cancellation notification: $e');
    }
  }

  Future<void> updateAppointmentNotes(int id, String notes) async {
    await _performApiOperation(() async {
      final updatedAppointment =
          await _appointmentService.updateAppointment(id, {'notes': notes});
      _updateAppointmentInList(updatedAppointment);
    });
  }

  Future<void> updateAppointment(int id, Map<String, dynamic> updates) async {
    await _performApiOperation(() async {
      final updatedAppointment =
          await _appointmentService.updateAppointment(id, updates);
      _updateAppointmentInList(updatedAppointment);
    });
  }

  // Helper methods for API operations
  Future<void> _performApiOperation(Future<void> Function() operation) async {
    _setLoading(true);
    _error = null;

    try {
      await operation();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<Appointment> _updateAppointmentViaApi(
    int id,
    Future<Appointment> Function(int) apiCall,
  ) async {
    Appointment? result;
    await _performApiOperation(() async {
      final updatedAppointment = await apiCall(id);
      _updateAppointmentInList(updatedAppointment);
      result = updatedAppointment;
    });
    if (result == null) {
      throw Exception('Failed to update appointment via API');
    }
    return result!;
  }

  void _updateAppointmentInList(Appointment updatedAppointment) {
    final index =
        _appointments.indexWhere((a) => a.id == updatedAppointment.id);
    if (index != -1) {
      _appointments[index] = updatedAppointment;
    }
  }

  // Convenience getters
  List<Appointment> getTodayAppointments() {
    return getAppointmentsByDate(DateTime.now());
  }

  List<Appointment> getUpcomingAppointments() {
    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));

    return _appointments.where((a) {
      final appointmentDate = DateTime.parse(a.startTime);
      return appointmentDate.isAfter(now) &&
          appointmentDate.isBefore(nextWeek) &&
          a.status != 'cancelled' &&
          a.status != 'completed';
    }).toList();
  }

  List<Appointment> getPendingAppointments() =>
      getAppointmentsByStatus('pending');
  List<Appointment> getInProgressAppointments() =>
      getAppointmentsByStatus('in_progress');
  List<Appointment> getCompletedAppointments() =>
      getAppointmentsByStatus('completed');
  List<Appointment> getCancelledAppointments() =>
      getAppointmentsByStatus('cancelled');

  // Statistics
  bool appointmentExists(int id) => _appointments.any((a) => a.id == id);

  int getAppointmentCountByStatus(String status) {
    return _appointments.where((a) => a.status == status).length;
  }

  double getCompletedRevenue() {
    return _appointments
        .where((a) => a.status == 'completed')
        .fold(0.0, (sum, a) => sum + (a.servicePrice ?? 0));
  }

  // Utility methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _appointmentService.dispose();
    super.dispose();
  }
}
