import 'package:flutter/material.dart';
import 'data/appointment_api.dart';
import 'models/appointment_model.dart';

class AppointmentProvider extends ChangeNotifier {
  final api = AppointmentApi();

  List<Appointment> appointments = [];
  bool loading = false;
  String? error;

  Future<void> load() async {
    _setLoading(true);
    try {
      appointments = await api.getAll();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> create(CreateAppointmentDto dto) async {
    _setLoading(true);
    try {
      final start = DateTime.parse(dto.startTime);
      final end = DateTime.parse(dto.endTime);
      if (!end.isAfter(start)) {
        throw Exception('Giờ kết thúc phải lớn hơn giờ bắt đầu');
      }
      final created = await api.create(dto);
      appointments.add(created);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> confirm(int id) => _pipeline(() async {
        final a = await api.confirm(id);
        _replace(a);
      });

  Future<void> checkin(int id) => _pipeline(() async {
        final a = await api.checkin(id, DateTime.now());
        _replace(a);
      });

  Future<void> checkout(int id) => _pipeline(() async {
        final a = await api.checkout(id, DateTime.now());
        _replace(a);
      });

  Future<void> cancel(int id) => _pipeline(() async {
        final a = await api.cancel(id);
        _replace(a);
      });

  Future<void> _pipeline(Future<void> Function() fn) async {
    _setLoading(true);
    try {
      await fn();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void _replace(Appointment updated) {
    final i = appointments.indexWhere((x) => x.id == updated.id);
    if (i >= 0) {
      appointments[i] = updated;
    } else {
      appointments.add(updated);
    }
  }

  void _setLoading(bool v) {
    loading = v;
    notifyListeners();
  }

  void _setError(String? msg) {
    error = msg;
    notifyListeners();
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
