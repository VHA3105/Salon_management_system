import 'package:flutter/material.dart';
import '../appointments/models/appointment_model.dart';
import '../appointments/services/appointment_service.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  final AppointmentService _appointmentService = AppointmentService();
  bool _isLoading = false;
  String? _error;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ===========================
  // GET ALL APPOINTMENTS FROM API
  // ===========================
  Future<void> loadAppointments() async {
    _setLoading(true);
    _error = null;

    try {
      _appointments = await _appointmentService.getAllAppointments();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ===========================
  // CREATE APPOINTMENT
  // ===========================
  Future<void> createAppointment(CreateAppointmentDto dto) async {
    _setLoading(true);
    _error = null;

    try {
      final newAppointment = await _appointmentService.createAppointment(dto);
      _appointments.add(newAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ===========================
  // GET BY ID
  // ===========================
  Appointment? getById(int id) {
    try {
      return _appointments.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  // ===========================
  // ACTIONS VỚI API
  // ===========================
  Future<void> confirm(int id) async {
    _setLoading(true);
    _error = null;

    try {
      final updatedAppointment = await _appointmentService.confirmAppointment(
        id,
      );
      _updateAppointmentInList(updatedAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> checkIn(int id) async {
    _setLoading(true);
    _error = null;

    try {
      final checkInTime = DateTime.now().toIso8601String();
      final updatedAppointment = await _appointmentService.checkinAppointment(
        id,
        checkInTime,
      );
      _updateAppointmentInList(updatedAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> checkOut(int id) async {
    _setLoading(true);
    _error = null;

    try {
      final checkOutTime = DateTime.now().toIso8601String();
      final updatedAppointment = await _appointmentService.checkoutAppointment(
        id,
        checkOutTime,
      );
      _updateAppointmentInList(updatedAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancel(int id) async {
    _setLoading(true);
    _error = null;

    try {
      final updatedAppointment = await _appointmentService.cancelAppointment(
        id,
      );
      _updateAppointmentInList(updatedAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ===========================
  // UPDATE NOTES VỚI API
  // ===========================
  Future<void> updateNotes(int id, String notes) async {
    _setLoading(true);
    _error = null;

    try {
      final updatedAppointment = await _appointmentService.updateAppointment(
        id,
        {'notes': notes},
      );
      _updateAppointmentInList(updatedAppointment);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // ===========================
  // HELPER METHODS
  // ===========================
  void _updateAppointmentInList(Appointment updatedAppointment) {
    final index = _appointments.indexWhere(
      (a) => a.id == updatedAppointment.id,
    );
    if (index != -1) {
      _appointments[index] = updatedAppointment;
    }
  }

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
