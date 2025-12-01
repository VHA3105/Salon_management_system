import 'dart:convert';
import 'package:http/http.dart' as http;
import 'services_model.dart';

class ServicesApi {
  final String baseUrl;
  final http.Client client;

  ServicesApi({String? baseUrl, http.Client? client})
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

  String get _endpoint => '$baseUrl/services';

  Future<List<ServiceModel>> findAll() async {
    final r = await client.get(Uri.parse(_endpoint), headers: _headers);
    _ensure(r);
    final data = json.decode(r.body) as List<dynamic>;
    return data.map((e) => ServiceModel.fromMap(e)).toList();
  }

  Future<ServiceModel> findOne(int id) async {
    final r = await client.get(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
    return ServiceModel.fromMap(json.decode(r.body));
  }

  Future<ServiceModel> create(CreateServiceDto dto) async {
    final r = await client.post(Uri.parse(_endpoint),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    return ServiceModel.fromMap(json.decode(r.body));
  }

  Future<ServiceModel> update(int id, UpdateServiceDto dto) async {
    final r = await client.patch(Uri.parse('$_endpoint/$id'),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    return ServiceModel.fromMap(json.decode(r.body));
  }

  Future<void> remove(int id) async {
    final r =
        await client.delete(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
  }

  Future<List<ServiceModel>> search(String query) async {
    if (query.trim().isEmpty) return findAll();
    final url = '$_endpoint/search?query=${Uri.encodeComponent(query.trim())}';
    final r = await client.get(Uri.parse(url), headers: _headers);
    _ensure(r);
    final data = json.decode(r.body) as List<dynamic>;
    return data.map((e) => ServiceModel.fromMap(e)).toList();
  }

  void dispose() => client.close();
}
