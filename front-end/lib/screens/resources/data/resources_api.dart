import 'dart:convert';
import 'package:http/http.dart' as http;

class ResourceModel {
  final int id;
  final String name;
  final String type;

  ResourceModel({required this.id, required this.name, required this.type});

  factory ResourceModel.fromMap(Map<String, dynamic> m) => ResourceModel(
      id: m['id'] as int, name: m['name'] as String, type: m['type'] as String);

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'type': type};
}

class CreateResourceDto {
  final String name;
  final String type;
  CreateResourceDto({required this.name, required this.type});
  Map<String, dynamic> toMap() => {'name': name, 'type': type};
}

class UpdateResourceDto {
  final String? name;
  final String? type;
  UpdateResourceDto({this.name, this.type});
  Map<String, dynamic> toMap() => {
        if (name != null) 'name': name,
        if (type != null) 'type': type,
      };
}

class ResourcesApi {
  final String baseUrl;
  final http.Client client;
  ResourcesApi({String? baseUrl, http.Client? client})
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

  String get _endpoint => '$baseUrl/resources';

  Future<List<ResourceModel>> findAll() async {
    final r = await client.get(Uri.parse(_endpoint), headers: _headers);
    _ensure(r);
    final data = json.decode(r.body) as List<dynamic>;
    return data.map((e) => ResourceModel.fromMap(e)).toList();
  }

  Future<ResourceModel> findOne(int id) async {
    final r = await client.get(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
    return ResourceModel.fromMap(json.decode(r.body));
  }

  Future<ResourceModel> create(CreateResourceDto dto) async {
    final r = await client.post(Uri.parse(_endpoint),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    return ResourceModel.fromMap(json.decode(r.body));
  }

  Future<ResourceModel> update(int id, UpdateResourceDto dto) async {
    final r = await client.patch(Uri.parse('$_endpoint/$id'),
        headers: _headers, body: json.encode(dto.toMap()));
    _ensure(r);
    return ResourceModel.fromMap(json.decode(r.body));
  }

  Future<void> remove(int id) async {
    final r =
        await client.delete(Uri.parse('$_endpoint/$id'), headers: _headers);
    _ensure(r);
  }

  void dispose() => client.close();
}
