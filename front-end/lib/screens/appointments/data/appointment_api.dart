import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/appointment_model.dart';

class AppointmentApi {
  final String baseUrl;
  final http.Client client;

  AppointmentApi({String? baseUrl, http.Client? client})
      : baseUrl = (baseUrl ?? 'http://localhost:3000').trim(),
        client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  dynamic _json(String src) => json.decode(src);
  void _ensure(http.Response r) {
    if (r.statusCode >= 400) {
      throw Exception('HTTP ${r.statusCode}: ${r.body}');
    }
  }

  String get _endpoint => '$baseUrl/appointments';

  Future<List<Appointment>> getAll() async {
    final r = await client.get(Uri.parse(_endpoint), headers: _headers);
    _ensure(r);
    final data = _json(r.body) as List<dynamic>;
    return data.map((e) => Appointment.fromMap(e)).toList();
  }

  Future<Appointment> create(CreateAppointmentDto dto) async {
    final r = await client.post(
      Uri.parse(_endpoint),
      headers: _headers,
      body: json.encode(dto.toMap()),
    );
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  Future<Appointment> getById(int id) async {
    final r = await client.get(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  Future<Appointment> confirm(int id) async {
    final r = await client.patch(Uri.parse('$_endpoint/$id/confirm'),
        headers: _headers);
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  Future<Appointment> checkin(int id, DateTime t) async {
    final r = await client.patch(
      Uri.parse('$_endpoint/$id/checkin'),
      headers: _headers,
      body: json.encode({'checkInTime': t.toIso8601String()}),
    );
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  Future<Appointment> checkout(int id, DateTime t) async {
    final r = await client.patch(
      Uri.parse('$_endpoint/$id/checkout'),
      headers: _headers,
      body: json.encode({'checkOutTime': t.toIso8601String()}),
    );
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  Future<Appointment> cancel(int id) async {
    final r = await client.patch(Uri.parse('$_endpoint/$id/cancel'),
        headers: _headers);
    _ensure(r);
    return Appointment.fromMap(_json(r.body));
  }

  void dispose() => client.close();
}
