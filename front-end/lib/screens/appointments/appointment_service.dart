import 'dart:math';
import 'models/appointment_model.dart';

class AppointmentService {
  // Danh sách appointments mock với trạng thái tiếng Việt
  final List<Appointment> _mockAppointments = [
    Appointment(
      id: 1,
      startTime: DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      endTime: DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
      checkInTime: '',
      checkOutTime: '',
      serviceId: 1,
      customerId: 1,
      ktvId: 1,
      resourceId: 1,
      status: 'chờ_xác_nhận',
      notes: 'Khách hàng mới, cần tư vấn kỹ',
      serviceName: 'Massage Thư Giãn',
      servicePrice: 250000,
      customerName: 'Nguyễn Văn A',
      ktvName: 'Trần Thị B',
    ),
    Appointment(
      id: 2,
      startTime: DateTime.now().add(const Duration(hours: 3)).toIso8601String(),
      endTime: DateTime.now().add(const Duration(hours: 4)).toIso8601String(),
      checkInTime: DateTime.now().toIso8601String(),
      checkOutTime: '',
      serviceId: 2,
      customerId: 2,
      ktvId: 2,
      resourceId: 2,
      status: 'đang_thực_hiện',
      notes: 'Khách hàng VIP, ưu tiên phục vụ',
      serviceName: 'Massage Trị Liệu',
      servicePrice: 350000,
      customerName: 'Lê Văn C',
      ktvName: 'Phạm Thị D',
    ),
    Appointment(
      id: 3,
      startTime: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      endTime: DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      checkInTime:
          DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      checkOutTime:
          DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      serviceId: 3,
      customerId: 3,
      ktvId: 1,
      resourceId: 1,
      status: 'hoàn_thành',
      notes: 'Khách hài lòng với dịch vụ',
      serviceName: 'Massage Chân',
      servicePrice: 200000,
      customerName: 'Phan Văn E',
      ktvName: 'Trần Thị B',
    ),
    Appointment(
      id: 4,
      startTime: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      endTime:
          DateTime.now().add(const Duration(days: 1, hours: 1)).toIso8601String(),
      checkInTime: '',
      checkOutTime: '',
      serviceId: 4,
      customerId: 4,
      ktvId: 3,
      resourceId: 3,
      status: 'đã_xác_nhận',
      notes: 'Đã xác nhận qua điện thoại, đến đúng giờ',
      serviceName: 'Massage Body',
      servicePrice: 400000,
      customerName: 'Hoàng Thị F',
      ktvName: 'Nguyễn Văn G',
    ),
    Appointment(
      id: 5,
      startTime: DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      endTime: DateTime.now()
          .subtract(const Duration(days: 1, hours: 1))
          .toIso8601String(),
      checkInTime: '',
      checkOutTime: '',
      serviceId: 5,
      customerId: 5,
      ktvId: 2,
      resourceId: 2,
      status: 'đã_hủy',
      notes: 'Khách bận đột xuất, hẹn lịch khác',
      serviceName: 'Massage Đầu',
      servicePrice: 150000,
      customerName: 'Võ Văn H',
      ktvName: 'Phạm Thị D',
    ),
  ];

  // Biến để theo dõi ID tiếp theo
  int _nextId = 6;

  // ===========================
  // ✅ CORE METHODS
  // ===========================

  // Lấy tất cả appointments
  Future<List<Appointment>> getAllAppointments() async {
    await _simulateNetworkDelay();
    return List<Appointment>.from(_mockAppointments);
  }

  // Tạo appointment mới với validation
  Future<Appointment> createAppointment(CreateAppointmentDto dto) async {
    await _simulateNetworkDelay();

    // ✅ VALIDATION: Kiểm tra trùng lịch
    await _checkForConflicts(dto);

    final newAppointment = Appointment(
      id: _nextId++,
      startTime: dto.startTime,
      endTime: dto.endTime ?? _calculateEndTime(dto.startTime, 60),
      checkInTime: dto.checkInTime ?? '',
      checkOutTime: dto.checkOutTime ?? '',
      serviceId: dto.serviceId,
      customerId: dto.customerId,
      ktvId: dto.ktvId ?? 1,
      resourceId: dto.resourceId ?? 1,
      status: 'chờ_xác_nhận', // ✅ MẶC ĐỊNH TIẾNG VIỆT
      notes: dto.notes ?? 'Lịch hẹn mới tạo',
      serviceName: _getServiceName(dto.serviceId),
      servicePrice: _getServicePrice(dto.serviceId),
      customerName: _getCustomerName(dto.customerId),
      ktvName: _getKtvName(dto.ktvId ?? 1),
    );

    _mockAppointments.add(newAppointment);
    return newAppointment;
  }

  // Lấy appointment theo ID
  Future<Appointment> getAppointmentById(int id) async {
    await _simulateNetworkDelay();

    final appointment = _mockAppointments.firstWhere(
      (appt) => appt.id == id,
      orElse: () => throw Exception('Không tìm thấy lịch hẹn với ID: $id'),
    );

    return appointment;
  }

  // Xác nhận appointment
  Future<Appointment> confirmAppointment(int id) async {
    await _simulateNetworkDelay();

    final appointment = await getAppointmentById(id);
    final updatedAppointment = appointment.copyWith(
      status: 'đã_xác_nhận', // ✅ TIẾNG VIỆT
    );

    _updateAppointmentInList(updatedAppointment);
    return updatedAppointment;
  }

  // Check-in appointment
  Future<Appointment> checkinAppointment(int id, String checkInTime) async {
    await _simulateNetworkDelay();

    final appointment = await getAppointmentById(id);
    final updatedAppointment = appointment.copyWith(
      checkInTime: checkInTime,
      status: 'đang_thực_hiện', // ✅ TIẾNG VIỆT
    );

    _updateAppointmentInList(updatedAppointment);
    return updatedAppointment;
  }

  // Check-out appointment
  Future<Appointment> checkoutAppointment(int id, String checkOutTime) async {
    await _simulateNetworkDelay();

    final appointment = await getAppointmentById(id);
    final updatedAppointment = appointment.copyWith(
      checkOutTime: checkOutTime,
      status: 'hoàn_thành', // ✅ TIẾNG VIỆT
    );

    _updateAppointmentInList(updatedAppointment);
    return updatedAppointment;
  }

  // Hủy appointment
  Future<Appointment> cancelAppointment(int id) async {
    await _simulateNetworkDelay();

    final appointment = await getAppointmentById(id);
    final updatedAppointment = appointment.copyWith(
      status: 'đã_hủy', // ✅ TIẾNG VIỆT
      notes: '${appointment.notes ?? ""}\n\nĐã hủy lịch hẹn',
    );

    _updateAppointmentInList(updatedAppointment);
    return updatedAppointment;
  }

  // Cập nhật appointment với validation
  Future<Appointment> updateAppointment(
      int id, Map<String, dynamic> updates) async {
    await _simulateNetworkDelay();

    final index = _mockAppointments.indexWhere((appt) => appt.id == id);
    if (index == -1) {
      throw Exception('Không tìm thấy lịch hẹn với ID: $id');
    }

    final oldAppointment = _mockAppointments[index];

    // ✅ VALIDATION: Kiểm tra ràng buộc thời gian khi update
    if (updates.containsKey('startTime') || updates.containsKey('endTime')) {
      final newStartTime =
          updates['startTime'] as String? ?? oldAppointment.startTime;
      final newEndTime =
          updates['endTime'] as String? ?? oldAppointment.endTime;

      _validateTimeConstraints(newStartTime, newEndTime);

      // Kiểm tra trùng lịch (trừ chính nó)
      await _checkForConflictsOnUpdate(id, newStartTime, newEndTime,
          oldAppointment.ktvId, oldAppointment.resourceId);
    }

    // Tạo appointment mới với các giá trị được cập nhật
    final updatedAppointment = oldAppointment.copyWith(
      startTime: updates['startTime'] as String?,
      endTime: updates['endTime'] as String?,
      checkInTime: updates['checkInTime'] as String?,
      checkOutTime: updates['checkOutTime'] as String?,
      status: updates['status'] as String?,
      notes: updates['notes'] as String?,
      ktvId: updates['ktvId'] as int?,
      resourceId: updates['resourceId'] as int?,
      serviceName: updates.containsKey('serviceId')
          ? _getServiceName(updates['serviceId'] as int)
          : null,
      servicePrice: updates.containsKey('serviceId')
          ? _getServicePrice(updates['serviceId'] as int)
          : null,
      customerName: updates.containsKey('customerId')
          ? _getCustomerName(updates['customerId'] as int)
          : null,
      ktvName: updates.containsKey('ktvId')
          ? _getKtvName(updates['ktvId'] as int)
          : null,
    );

    _mockAppointments[index] = updatedAppointment;
    return updatedAppointment;
  }

  // ===========================
  // ✅ VALIDATION METHODS
  // ===========================

  // Kiểm tra ràng buộc thời gian
  void _validateTimeConstraints(String startTime, String endTime) {
    final start = DateTime.parse(startTime);
    final end = DateTime.parse(endTime);
    final duration = end.difference(start);

    if (duration.inMinutes < 30) {
      throw Exception(
          'Thời gian kết thúc phải sau ít nhất 30 phút so với thời gian bắt đầu');
    }

    // ✅ SỬA: CHỈ SO SÁNH ĐẾN PHÚT, BỎ QUA GIÂY VÀ MILI GIÂY
    final now = DateTime.now();
    final currentTimeWithoutSeconds = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );

    final startTimeWithoutSeconds = DateTime(
      start.year,
      start.month,
      start.day,
      start.hour,
      start.minute,
    );

    if (startTimeWithoutSeconds.isBefore(currentTimeWithoutSeconds)) {
      throw Exception('Thời gian bắt đầu không thể ở quá khứ');
    }

    if (end.isBefore(start)) {
      throw Exception('Thời gian kết thúc không thể trước thời gian bắt đầu');
    }
  }

  // Kiểm tra trùng lịch khi tạo mới
  Future<void> _checkForConflicts(CreateAppointmentDto dto) async {
    final newStart = DateTime.parse(dto.startTime);
    final newEnd = dto.endTime != null
        ? DateTime.parse(dto.endTime!)
        : newStart.add(const Duration(minutes: 60));

    for (final existingAppt in _mockAppointments) {
      // Bỏ qua các appointment đã hủy
      if (existingAppt.status == 'đã_hủy') continue;

      final existingStart = DateTime.parse(existingAppt.startTime);
      final existingEnd = existingAppt.endTime.isNotEmpty
          ? DateTime.parse(existingAppt.endTime)
          : existingStart.add(const Duration(minutes: 60));

      // Kiểm tra trùng KTV
      if (dto.ktvId == existingAppt.ktvId) {
        final hasConflict =
            _hasTimeConflict(newStart, newEnd, existingStart, existingEnd);
        if (hasConflict) {
          throw Exception(
              'KTV ${_getKtvName(dto.ktvId!)} đã có lịch làm việc trong khoảng thời gian này (${_formatTime(existingStart)} - ${_formatTime(existingEnd)})');
        }
      }

      // Kiểm tra trùng phòng
      if (dto.resourceId == existingAppt.resourceId) {
        final hasConflict =
            _hasTimeConflict(newStart, newEnd, existingStart, existingEnd);
        if (hasConflict) {
          throw Exception(
              'Phòng ${dto.resourceId} đã được đặt trong khoảng thời gian này (${_formatTime(existingStart)} - ${_formatTime(existingEnd)})');
        }
      }
    }
  }

  // Kiểm tra trùng lịch khi update
  Future<void> _checkForConflictsOnUpdate(int appointmentId,
      String newStartTime, String newEndTime, int ktvId, int resourceId) async {
    final newStart = DateTime.parse(newStartTime);
    final newEnd = DateTime.parse(newEndTime);

    for (final existingAppt in _mockAppointments) {
      // Bỏ qua chính appointment đang update và các appointment đã hủy
      if (existingAppt.id == appointmentId || existingAppt.status == 'đã_hủy') {
        continue;
      }

      final existingStart = DateTime.parse(existingAppt.startTime);
      final existingEnd = existingAppt.endTime.isNotEmpty
          ? DateTime.parse(existingAppt.endTime)
          : existingStart.add(const Duration(minutes: 60));

      // Kiểm tra trùng KTV
      if (ktvId == existingAppt.ktvId) {
        final hasConflict =
            _hasTimeConflict(newStart, newEnd, existingStart, existingEnd);
        if (hasConflict) {
          throw Exception(
              'KTV ${_getKtvName(ktvId)} đã có lịch làm việc khác trong khoảng thời gian này (${_formatTime(existingStart)} - ${_formatTime(existingEnd)})');
        }
      }

      // Kiểm tra trùng phòng
      if (resourceId == existingAppt.resourceId) {
        final hasConflict =
            _hasTimeConflict(newStart, newEnd, existingStart, existingEnd);
        if (hasConflict) {
          throw Exception(
              'Phòng $resourceId đã được đặt cho lịch hẹn khác trong khoảng thời gian này (${_formatTime(existingStart)} - ${_formatTime(existingEnd)})');
        }
      }
    }
  }

  // Kiểm tra xung đột thời gian
  bool _hasTimeConflict(
      DateTime start1, DateTime end1, DateTime start2, DateTime end2) {
    return start1.isBefore(end2) && end1.isAfter(start2);
  }

  // ===========================
  // ✅ QUERY METHODS
  // ===========================

  // Lấy appointments theo ngày
  Future<List<Appointment>> getAppointmentsByDate(String date) async {
    await _simulateNetworkDelay();

    final filteredAppointments = _mockAppointments.where((appt) {
      return appt.startTime.contains(date);
    }).toList();

    return filteredAppointments;
  }

  // Lấy appointments theo trạng thái
  Future<List<Appointment>> getAppointmentsByStatus(String status) async {
    await _simulateNetworkDelay();

    final filteredAppointments = _mockAppointments.where((appt) {
      return appt.status == status;
    }).toList();

    return filteredAppointments;
  }

  // Lấy appointments hôm nay
  Future<List<Appointment>> getTodayAppointments() async {
    await _simulateNetworkDelay();

    final today = DateTime.now();
    final todayString =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    return _mockAppointments.where((appt) {
      return appt.startTime.contains(todayString);
    }).toList();
  }

  // Lấy appointments sắp tới (7 ngày tới)
  Future<List<Appointment>> getUpcomingAppointments() async {
    await _simulateNetworkDelay();

    final now = DateTime.now();
    final nextWeek = now.add(const Duration(days: 7));

    return _mockAppointments.where((appt) {
      final appointmentDate = DateTime.parse(appt.startTime);
      return appointmentDate.isAfter(now) &&
          appointmentDate.isBefore(nextWeek) &&
          appt.status != 'đã_hủy';
    }).toList();
  }

  // Lấy danh sách khung giờ available
  Future<List<DateTime>> getAvailableTimeSlots(
      DateTime date, int ktvId, int resourceId, int durationMinutes) async {
    await _simulateNetworkDelay();

    final availableSlots = <DateTime>[];
    final startOfDay =
        DateTime(date.year, date.month, date.day, 8, 0); // Bắt đầu từ 8:00
    final endOfDay =
        DateTime(date.year, date.month, date.day, 22, 0); // Kết thúc lúc 22:00

    DateTime currentSlot = startOfDay;

    while (currentSlot.isBefore(endOfDay)) {
      final slotEnd =
          currentSlot.add(Duration(minutes: max(durationMinutes, 30)));

      if (slotEnd.isAfter(endOfDay)) break;

      // Kiểm tra xem khung giờ có available không
      final isAvailable =
          await _isTimeSlotAvailable(currentSlot, slotEnd, ktvId, resourceId);
      if (isAvailable) {
        availableSlots.add(currentSlot);
      }

      currentSlot = currentSlot.add(const Duration(minutes: 30)); // Bước nhảy 30 phút
    }

    return availableSlots;
  }

  // Kiểm tra khung giờ có available không
  Future<bool> _isTimeSlotAvailable(
      DateTime start, DateTime end, int ktvId, int resourceId) async {
    for (final appointment in _mockAppointments) {
      if (appointment.status == 'đã_hủy') continue;

      final apptStart = DateTime.parse(appointment.startTime);
      final apptEnd = appointment.endTime.isNotEmpty
          ? DateTime.parse(appointment.endTime)
          : apptStart.add(const Duration(minutes: 60));

      // Kiểm tra cùng ngày
      if (apptStart.year == start.year &&
          apptStart.month == start.month &&
          apptStart.day == start.day) {
        // Kiểm tra trùng KTV
        if (appointment.ktvId == ktvId) {
          if (_hasTimeConflict(start, end, apptStart, apptEnd)) {
            return false;
          }
        }

        // Kiểm tra trùng phòng
        if (appointment.resourceId == resourceId) {
          if (_hasTimeConflict(start, end, apptStart, apptEnd)) {
            return false;
          }
        }
      }
    }
    return true;
  }

  // Xóa appointment
  Future<void> deleteAppointment(int id) async {
    await _simulateNetworkDelay();

    final exists = _mockAppointments.any((appt) => appt.id == id);
    if (!exists) {
      throw Exception('Không tìm thấy lịch hẹn với ID: $id');
    }

    _mockAppointments.removeWhere((appt) => appt.id == id);
  }

  // ===========================
  // ✅ HELPER METHODS
  // ===========================

  // Tính thời gian kết thúc mặc định (ít nhất 30 phút)
  String _calculateEndTime(String startTime, int durationMinutes) {
    try {
      final start = DateTime.parse(startTime);
      final minDuration =
          Duration(minutes: max(durationMinutes, 30)); // Ít nhất 30 phút
      final end = start.add(minDuration);
      return end.toIso8601String();
    } catch (e) {
      return startTime;
    }
  }

  // Cập nhật appointment trong danh sách
  void _updateAppointmentInList(Appointment updatedAppointment) {
    final index =
        _mockAppointments.indexWhere((a) => a.id == updatedAppointment.id);
    if (index != -1) {
      _mockAppointments[index] = updatedAppointment;
    }
  }

  // Lấy tên dịch vụ dựa trên serviceId
  String _getServiceName(int serviceId) {
    final services = {
      1: 'Massage Thư Giãn',
      2: 'Massage Trị Liệu',
      3: 'Massage Chân',
      4: 'Massage Body',
      5: 'Massage Đầu',
      6: 'Massage Toàn Thân',
      7: 'Massage Thái',
      8: 'Massage Shiatsu',
    };
    return services[serviceId] ?? 'Dịch vụ $serviceId';
  }

  // Lấy giá dịch vụ dựa trên serviceId
  double _getServicePrice(int serviceId) {
    final prices = {
      1: 250000.0,
      2: 350000.0,
      3: 200000.0,
      4: 400000.0,
      5: 150000.0,
      6: 300000.0,
      7: 450000.0,
      8: 500000.0,
    };
    return prices[serviceId] ?? 200000.0;
  }

  // Lấy tên khách hàng dựa trên customerId
  String _getCustomerName(int customerId) {
    final customers = {
      1: 'Nguyễn Văn A',
      2: 'Lê Văn C',
      3: 'Phan Văn E',
      4: 'Hoàng Thị F',
      5: 'Võ Văn H',
      6: 'Trần Thị I',
      7: 'Phạm Văn K',
      8: 'Đặng Thị L',
    };
    return customers[customerId] ?? 'Khách hàng $customerId';
  }

  // Lấy tên KTV dựa trên ktvId
  String _getKtvName(int ktvId) {
    final ktvs = {
      1: 'Trần Thị B',
      2: 'Phạm Thị D',
      3: 'Nguyễn Văn G',
      4: 'Lê Thị H',
      5: 'Võ Văn I',
    };
    return ktvs[ktvId] ?? 'KTV $ktvId';
  }

  // Định dạng thời gian
  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // Giả lập delay mạng
  Future<void> _simulateNetworkDelay() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  // Lấy số lượng appointments theo trạng thái
  Map<String, int> getAppointmentsCountByStatus() {
    final counts = <String, int>{};
    for (final appointment in _mockAppointments) {
      counts[appointment.status] = (counts[appointment.status] ?? 0) + 1;
    }
    return counts;
  }

  // Lấy tổng doanh thu từ các appointments đã hoàn thành
  double getTotalRevenue() {
    return _mockAppointments
        .where((appt) => appt.status == 'hoàn_thành')
        .fold(0.0, (sum, appt) => sum + (appt.servicePrice ?? 0));
  }

  // Tìm kiếm appointments theo tên khách hàng, dịch vụ, KTV
  Future<List<Appointment>> searchAppointments(String query) async {
    await _simulateNetworkDelay();

    if (query.isEmpty) {
      return _mockAppointments;
    }

    final lowerQuery = query.toLowerCase();
    return _mockAppointments.where((appt) {
      return (appt.customerName?.toLowerCase().contains(lowerQuery) ?? false) ||
          (appt.serviceName?.toLowerCase().contains(lowerQuery) ?? false) ||
          (appt.ktvName?.toLowerCase().contains(lowerQuery) ?? false) ||
          (appt.notes?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  // Lấy appointments đang chờ xác nhận
  Future<List<Appointment>> getPendingAppointments() async {
    await _simulateNetworkDelay();
    return _mockAppointments
        .where((appt) => appt.status == 'chờ_xác_nhận')
        .toList();
  }

  // Lấy appointments đang thực hiện
  Future<List<Appointment>> getInProgressAppointments() async {
    await _simulateNetworkDelay();
    return _mockAppointments
        .where((appt) => appt.status == 'đang_thực_hiện')
        .toList();
  }

  // Lấy appointments đã hoàn thành
  Future<List<Appointment>> getCompletedAppointments() async {
    await _simulateNetworkDelay();
    return _mockAppointments
        .where((appt) => appt.status == 'hoàn_thành')
        .toList();
  }

  // Lấy appointments đã hủy
  Future<List<Appointment>> getCancelledAppointments() async {
    await _simulateNetworkDelay();
    return _mockAppointments.where((appt) => appt.status == 'đã_hủy').toList();
  }

  void dispose() {}
}
