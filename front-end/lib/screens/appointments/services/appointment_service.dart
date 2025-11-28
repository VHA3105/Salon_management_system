import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/appointment_model.dart';

class AppointmentService {
  static const String _baseUrl = 'http://localhost:3000/api';

  final http.Client client;

  AppointmentService({http.Client? client}) : client = client ?? http.Client();

  // ===========================
  // HEADERS
  // ===========================
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ===========================
  // ERROR HANDLING
  // ===========================
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
  }

  // ===========================
  // CREATE APPOINTMENT
  // ===========================
  Future<Appointment> createAppointment(CreateAppointmentDto dto) async {
    final response = await client.post(
      Uri.parse(_baseUrl),
      headers: _headers,
      body: json.encode(dto.toMap()),
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // GET ALL APPOINTMENTS
  // ===========================
  Future<List<Appointment>> getAllAppointments() async {
    final response = await client.get(Uri.parse(_baseUrl), headers: _headers);

    _handleError(response);

    final List<dynamic> data = json.decode(response.body);
    return data.map((item) => Appointment.fromMap(item)).toList();
  }

  // ===========================
  // GET APPOINTMENT BY ID
  // ===========================
  Future<Appointment> getAppointmentById(int id) async {
    final response = await client.get(
      Uri.parse('$_baseUrl/$id'),
      headers: _headers,
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // CONFIRM APPOINTMENT
  // ===========================
  Future<Appointment> confirmAppointment(int id) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$id/confirm'),
      headers: _headers,
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // CHECK-IN APPOINTMENT
  // ===========================
  Future<Appointment> checkinAppointment(int id, String checkInTime) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$id/checkin'),
      headers: _headers,
      body: json.encode({'checkInTime': checkInTime}),
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // CHECK-OUT APPOINTMENT
  // ===========================
  Future<Appointment> checkoutAppointment(int id, String checkOutTime) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$id/checkout'),
      headers: _headers,
      body: json.encode({'checkOutTime': checkOutTime}),
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // CANCEL APPOINTMENT
  // ===========================
  Future<Appointment> cancelAppointment(int id) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$id/cancel'),
      headers: _headers,
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  // ===========================
  // UPDATE APPOINTMENT (PATCH)
  // ===========================
  Future<Appointment> updateAppointment(
    int id,
    Map<String, dynamic> updates,
  ) async {
    final response = await client.patch(
      Uri.parse('$_baseUrl/$id'),
      headers: _headers,
      body: json.encode(updates),
    );

    _handleError(response);

    final Map<String, dynamic> data = json.decode(response.body);
    return Appointment.fromMap(data);
  }

  void dispose() {
    client.close();
  }
}
