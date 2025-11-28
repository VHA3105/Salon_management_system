import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/appointment_model.dart';

class AppointmentService {
  static const String _baseUrl = 'http://localhost:3000/api';
  static const String _appointmentsEndpoint = '$_baseUrl/appointments';

  final http.Client client;

  AppointmentService({http.Client? client}) : client = client ?? http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // ✅ ĐÃ SỬA: Chỉ xử lý thực sự là lỗi (status >= 400)
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      print('🔴 API ERROR: ${response.statusCode} - ${response.body}');
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
    // Status 200-399: không in gì (không phải lỗi)
  }

  void _logRequest(String method, String url, [dynamic body]) {
    print('🚀 API $method: $url');
    if (body != null) {
      print('📦 Request Body: $body');
    }
  }

  void _logResponse(String method, dynamic data) {
    print('✅ API $method Response: $data');
  }

  Future<List<Appointment>> getAllAppointments() async {
    _logRequest('GET', _appointmentsEndpoint);

    final response = await client.get(
      Uri.parse(_appointmentsEndpoint),
      headers: _headers,
    );

    _handleError(response);
    final List<dynamic> data = json.decode(response.body);

    // ✅ ĐÃ SỬA: Log chính xác trạng thái
    if (data.isEmpty) {
      print('✅ API GET ALL Response: No appointments found');
    } else {
      print('✅ API GET ALL Response: Found ${data.length} appointments');
    }

    final appointments = data.map((item) => Appointment.fromMap(item)).toList();

    // DEBUG: In ra appointment đầu tiên để kiểm tra
    if (appointments.isNotEmpty) {
      print('📋 First appointment: ${appointments.first}');
    }

    return appointments;
  }

  Future<Appointment> createAppointment(CreateAppointmentDto dto) async {
    final body = json.encode(dto.toMap());
    _logRequest('POST', _appointmentsEndpoint, body);

    final response = await client.post(
      Uri.parse(_appointmentsEndpoint),
      headers: _headers,
      body: body,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('CREATE', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> getAppointmentById(int id) async {
    final url = '$_appointmentsEndpoint/$id';
    _logRequest('GET', url);

    final response = await client.get(
      Uri.parse(url),
      headers: _headers,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('GET BY ID', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> confirmAppointment(int id) async {
    final url = '$_appointmentsEndpoint/$id/confirm';
    _logRequest('PATCH', url);

    final response = await client.patch(
      Uri.parse(url),
      headers: _headers,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('CONFIRM', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> checkinAppointment(int id, String checkInTime) async {
    final url = '$_appointmentsEndpoint/$id/checkin';
    final body = json.encode({'checkInTime': checkInTime});
    _logRequest('PATCH', url, body);

    final response = await client.patch(
      Uri.parse(url),
      headers: _headers,
      body: body,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('CHECKIN', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> checkoutAppointment(int id, String checkOutTime) async {
    final url = '$_appointmentsEndpoint/$id/checkout';
    final body = json.encode({'checkOutTime': checkOutTime});
    _logRequest('PATCH', url, body);

    final response = await client.patch(
      Uri.parse(url),
      headers: _headers,
      body: body,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('CHECKOUT', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> cancelAppointment(int id) async {
    final url = '$_appointmentsEndpoint/$id/cancel';
    _logRequest('PATCH', url);

    final response = await client.patch(
      Uri.parse(url),
      headers: _headers,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('CANCEL', data);
    return Appointment.fromMap(data);
  }

  Future<Appointment> updateAppointment(
      int id, Map<String, dynamic> updates) async {
    final url = '$_appointmentsEndpoint/$id';
    final body = json.encode(updates);
    _logRequest('PATCH', url, body);

    final response = await client.patch(
      Uri.parse(url),
      headers: _headers,
      body: body,
    );

    _handleError(response);
    final Map<String, dynamic> data = json.decode(response.body);
    _logResponse('UPDATE', data);
    return Appointment.fromMap(data);
  }

  // ✅ THÊM: Method để lấy appointments theo ngày
  Future<List<Appointment>> getAppointmentsByDate(String date) async {
    final url = '$_appointmentsEndpoint?date=$date';
    _logRequest('GET', url);

    final response = await client.get(
      Uri.parse(url),
      headers: _headers,
    );

    _handleError(response);
    final List<dynamic> data = json.decode(response.body);

    if (data.isEmpty) {
      print('✅ API GET BY DATE Response: No appointments found for $date');
    } else {
      print(
          '✅ API GET BY DATE Response: Found ${data.length} appointments for $date');
    }

    return data.map((item) => Appointment.fromMap(item)).toList();
  }

  // ✅ THÊM: Method để lấy appointments theo trạng thái
  Future<List<Appointment>> getAppointmentsByStatus(String status) async {
    final url = '$_appointmentsEndpoint?status=$status';
    _logRequest('GET', url);

    final response = await client.get(
      Uri.parse(url),
      headers: _headers,
    );

    _handleError(response);
    final List<dynamic> data = json.decode(response.body);

    if (data.isEmpty) {
      print('✅ API GET BY STATUS Response: No $status appointments found');
    } else {
      print(
          '✅ API GET BY STATUS Response: Found ${data.length} $status appointments');
    }

    return data.map((item) => Appointment.fromMap(item)).toList();
  }

  void dispose() {
    client.close();
  }
}
