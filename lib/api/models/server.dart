import 'package:uuid/uuid.dart';

class ServerConnection {
  final String id;
  final String name;
  final String host;
  final int port;
  final bool useTls;
  final String? accessToken;
  final String? webhookId;
  final bool isCloud;
  final String? cloudUrl;
  final String? version;
  final DateTime lastConnected;

  ServerConnection({
    String? id,
    this.name = 'OVYON Server',
    required this.host,
    this.port = 8123,
    this.useTls = true,
    this.accessToken,
    this.webhookId,
    this.isCloud = false,
    this.cloudUrl,
    this.version,
    DateTime? lastConnected,
  })  : id = id ?? const Uuid().v4(),
        lastConnected = lastConnected ?? DateTime.now();

  String get baseUrl {
    final scheme = useTls ? 'https' : 'http';
    return '$scheme://$host:$port';
  }

  String get wsUrl {
    final scheme = useTls ? 'wss' : 'ws';
    return '$scheme://$host:$port/api/websocket';
  }

  factory ServerConnection.fromJson(Map<String, dynamic> json) {
    return ServerConnection(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'OVYON Server',
      host: json['host'] as String,
      port: json['port'] as int? ?? 8123,
      useTls: json['use_tls'] as bool? ?? true,
      accessToken: json['access_token'] as String?,
      webhookId: json['webhook_id'] as String?,
      isCloud: json['is_cloud'] as bool? ?? false,
      cloudUrl: json['cloud_url'] as String?,
      version: json['version'] as String?,
      lastConnected: DateTime.tryParse(json['last_connected'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'use_tls': useTls,
        'access_token': accessToken,
        'webhook_id': webhookId,
        'is_cloud': isCloud,
        'cloud_url': cloudUrl,
        'version': version,
        'last_connected': lastConnected.toIso8601String(),
      };
}

class DiscoveredServer {
  final String host;
  final int port;
  final String? name;
  final String? version;
  final bool requiresAuth;

  DiscoveredServer({
    required this.host,
    this.port = 8123,
    this.name,
    this.version,
    this.requiresAuth = true,
  });

  factory DiscoveredServer.fromMdns(Map<String, dynamic> data) {
    return DiscoveredServer(
      host: data['host'] as String,
      port: data['port'] as int? ?? 8123,
      name: data['name'] as String?,
      version: data['version'] as String?,
      requiresAuth: data['requires_auth'] as bool? ?? true,
    );
  }

  factory DiscoveredServer.fromUrl(String url) {
    final uri = Uri.parse(url);
    return DiscoveredServer(
      host: uri.host,
      port: uri.port,
    );
  }

  String get baseUrl => 'https://$host:$port';
}
