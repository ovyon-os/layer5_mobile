import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ovyon_mobile/api/models/server.dart';

class AuthManager {
  final FlutterSecureStorage secureStorage;
  final SharedPreferences prefs;
  final List<VoidCallback> _listeners = [];

  AuthManager({
    required this.secureStorage,
    required this.prefs,
  });

  ServerConnection? _server;
  ServerConnection? get server => _server;
  bool get isLoggedIn => _server?.accessToken != null;
  bool get hasServers => _server != null;

  void addListener(VoidCallback listener) => _listeners.add(listener);
  void removeListener(VoidCallback listener) => _listeners.remove(listener);
  void _notifyListeners() {
    for (final l in _listeners) {
      l();
    }
  }

  Future<void> loadServer() async {
    final jsonStr = prefs.getString('server');
    if (jsonStr != null) {
      try {
        final decoded = jsonDecode(jsonStr);
        if (decoded is List && decoded.isNotEmpty) {
          _server = ServerConnection.fromJson(decoded[0] as Map<String, dynamic>);
        } else if (decoded is Map<String, dynamic>) {
          _server = ServerConnection.fromJson(decoded);
        }
        _notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> saveServer(ServerConnection server) async {
    _server = server;
    await prefs.setString('server', jsonEncode([server.toJson()]));
    if (server.accessToken != null) {
      await secureStorage.write(key: 'access_token', value: server.accessToken);
    }
    _notifyListeners();
  }

  Future<void> setAccessToken(String token) async {
    if (_server != null) {
      _server = ServerConnection(
        id: _server!.id,
        name: _server!.name,
        host: _server!.host,
        port: _server!.port,
        useTls: _server!.useTls,
        accessToken: token,
        version: _server!.version,
      );
      await saveServer(_server!);
    }
  }

  Future<String?> getAccessToken() async {
    return secureStorage.read(key: 'access_token');
  }

  Future<bool> clearAccessToken() async {
    if (_server != null) {
      _server = ServerConnection(
        id: _server!.id,
        name: _server!.name,
        host: _server!.host,
        port: _server!.port,
        useTls: _server!.useTls,
      );
    }
    await secureStorage.delete(key: 'access_token');
    _notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await prefs.remove('server');
    await secureStorage.deleteAll();
    _server = null;
    _notifyListeners();
  }
}
