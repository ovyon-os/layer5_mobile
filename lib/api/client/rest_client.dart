import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ovyon_mobile/api/auth/auth_manager.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/api/models/area.dart';
import 'package:ovyon_mobile/api/models/server.dart';

class RestClient {
  final AuthManager authManager;
  http.Client? _httpClient;

  RestClient({required this.authManager});

  http.Client get client => _httpClient ??= http.Client();

  String get _baseUrl => authManager.server?.baseUrl ?? '';
  String? get _token => authManager.server?.accessToken;

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      };

  Future<List<Entity>> getStates() async {
    final response = await client.get(
      Uri.parse('$_baseUrl/api/states'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch states: ${response.statusCode}');
    }
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data.map((e) => Entity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Entity> getState(String entityId) async {
    final response = await client.get(
      Uri.parse('$_baseUrl/api/states/$entityId'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch state: ${response.statusCode}');
    }
    return Entity.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> callService(String domain, String service, Map<String, dynamic> data) async {
    final response = await client.post(
      Uri.parse('$_baseUrl/api/services/$domain/$service'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Service call failed: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> callEntityService(String domain, String service, String entityId,
      {Map<String, dynamic>? extra}) async {
    final data = <String, dynamic>{'entity_id': entityId};
    if (extra != null) data.addAll(extra);
    await callService(domain, service, data);
  }

  Future<Map<String, dynamic>> getConfig() async {
    final response = await client.get(
      Uri.parse('$_baseUrl/api/config'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<Area>> getAreas() async {
    final response = await client.get(
      Uri.parse('$_baseUrl/api/states'),
      headers: _headers,
    );
    if (response.statusCode != 200) return [];
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final areaNames = <String, String>{};
    for (final e in data) {
      final attrs = e['attributes'] as Map<String, dynamic>?;
      final area = attrs?['area_name']?.toString();
      final deviceId = attrs?['device_id']?.toString();
      if (area != null && deviceId != null) {
        areaNames[deviceId] = area;
      }
    }
    return areaNames.entries
        .map((e) => Area(areaId: e.key, name: e.value))
        .toList();
  }

  Future<List<DiscoveredServer>> discoverServers() async {
    try {
      final response = await client.get(
        Uri.parse('https://homeassistant.local:8123/api/discovery_info'),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return [
          DiscoveredServer(
            host: data['host']?.toString() ?? 'homeassistant.local',
            port: data['port'] as int? ?? 8123,
            name: data['location_name']?.toString(),
            version: data['version']?.toString(),
          ),
        ];
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>?> checkServer(String url) async {
    try {
      final response = await client.get(Uri.parse('$url/api/')).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> validateToken() async {
    try {
      final response = await client.get(
        Uri.parse('$_baseUrl/api/'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getServices() async {
    final response = await client.get(
      Uri.parse('$_baseUrl/api/services'),
      headers: _headers,
    );
    if (response.statusCode != 200) return {};
    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final result = <String, dynamic>{};
    for (final svc in data) {
      result[svc['domain'] as String] = svc['services'];
    }
    return result;
  }

  void dispose() {
    _httpClient?.close();
    _httpClient = null;
  }
}
