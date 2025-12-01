import 'dart:convert';
import 'package:http/http.dart' as http;
import 'customers_model.dart';

class CustomersApi {
  final String baseUrl;
  final http.Client client;
  CustomersApi({String? baseUrl, http.Client? client})
      : baseUrl = (baseUrl ?? 'http://localhost:3000/api').trim(),
        client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  void _ensure(http.Response r) {
    if (r.statusCode >= 400) {
      throw Exception('HTTP ${r.statusCode}: ${r.body}');
    }
  }

  String get _endpoint => '$baseUrl/customers';

  List<CustomerModel> _parseList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(CustomerModel.fromMap)
          .toList();
    }
    if (raw is Map<String, dynamic> && raw['data'] is List) {
      return (raw['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(CustomerModel.fromMap)
          .toList();
    }
    return [];
  }

  Future<List<CustomerModel>> findAll() async {
    final r = await client.get(Uri.parse(_endpoint), headers: _headers);
    _ensure(r);
    final decoded = json.decode(r.body);
    return _parseList(decoded);
  }

  Future<List<CustomerModel>> search(String query) async {
    if (query.trim().isEmpty) return findAll();
    final r = await client.get(
      Uri.parse('$_endpoint/search/${Uri.encodeComponent(query.trim())}'),
      headers: _headers,
    );
    _ensure(r);
    final decoded = json.decode(r.body);
    return _parseList(decoded);
  }

  Future<CustomerModel> create(CreateCustomerDto dto) async {
    final r = await client.post(Uri.parse(_endpoint),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    final decoded = json.decode(r.body);
    return CustomerModel.fromMap(decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map));
  }

  Future<CustomerModel> update(int id, UpdateCustomerDto dto) async {
    final r = await client.patch(Uri.parse('$_endpoint/$id'),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    final decoded = json.decode(r.body);
    return CustomerModel.fromMap(decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map));
  }

  Future<void> remove(int id) async {
    final r =
        await client.delete(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
  }

  void dispose() => client.close();
}
