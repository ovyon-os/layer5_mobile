import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:ovyon_mobile/api/auth/auth_manager.dart';
import 'package:ovyon_mobile/api/models/state_changed.dart';
import 'package:ovyon_mobile/api/models/entity.dart';

enum ConnectionState { disconnected, connecting, connected }

class WebSocketClient {
  final AuthManager authManager;
  WebSocketChannel? _channel;
  int _messageId = 1;
  final _stateController = StreamController<List<Entity>>.broadcast();
  final _eventController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionStateController = StreamController<ConnectionState>.broadcast();
  final _messageCompleters = <int, Completer<Map<String, dynamic>>>{};
  Timer? _reconnectTimer;
  Timer? _pingTimer;
  bool _disposed = false;

  WebSocketClient({required this.authManager}) {
    authManager.addListener(_onAuthChange);
  }

  Stream<List<Entity>> get stateStream => _stateController.stream;
  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;
  Stream<ConnectionState> get connectionStateStream => _connectionStateController.stream;
  ConnectionState _connectionState = ConnectionState.disconnected;

  void _onAuthChange() {
    if (authManager.isLoggedIn) {
      connect();
    } else {
      disconnect();
    }
  }

  Future<void> connect() async {
    if (_connectionState == ConnectionState.connected) return;
    final wsUrl = authManager.server?.wsUrl;
    if (wsUrl == null) return;

    _connectionState = ConnectionState.connecting;
    _connectionStateController.add(_connectionState);

    try {
      final uri = Uri.parse(wsUrl);
      _channel = WebSocketChannel.connect(uri);

      await _channel!.ready;
      await _authenticate();

      _connectionState = ConnectionState.connected;
      _connectionStateController.add(_connectionState);

      _startPing();
      _listen();
    } catch (e) {
      _connectionState = ConnectionState.disconnected;
      _connectionStateController.add(_connectionState);
      _scheduleReconnect();
    }
  }

  Future<void> _authenticate() async {
    final token = authManager.server?.accessToken;
    if (token == null) throw Exception('No access token');

    final authMessage = await _sendMessageWithResponse({
      'type': 'auth',
      'access_token': token,
    });
    if (authMessage['type'] != 'auth_ok') {
      throw Exception('WebSocket auth failed: ${authMessage['message']}');
    }
  }

  void _listen() {
    _channel!.stream.listen(
      (data) {
        try {
          final msg = jsonDecode(data as String) as Map<String, dynamic>;
          _handleMessage(msg);
        } catch (_) {}
      },
      onError: (error) {
        _handleDisconnect();
      },
      onDone: () {
        _handleDisconnect();
      },
    );
  }

  void _handleMessage(Map<String, dynamic> msg) {
    final type = msg['type'] as String?;
    final id = msg['id'] as int?;

    if (id != null && _messageCompleters.containsKey(id)) {
      _messageCompleters.remove(id)!.complete(msg);
      return;
    }

    switch (type) {
      case 'event':
        final eventData = msg['event'] as Map<String, dynamic>?;
        if (eventData != null) {
          _eventController.add(eventData);
        }
        break;
      case 'result':
        break;
    }
  }

  void _handleDisconnect() {
    _connectionState = ConnectionState.disconnected;
    _connectionStateController.add(_connectionState);
    _pingTimer?.cancel();
    if (!_disposed) _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      if (!_disposed) connect();
    });
  }

  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      sendMessage({'type': 'ping'});
    });
  }

  Future<Map<String, dynamic>> sendMessageWithResponse(Map<String, dynamic> message) async {
    return _sendMessageWithResponse(message);
  }

  Future<Map<String, dynamic>> _sendMessageWithResponse(Map<String, dynamic> message) async {
    final id = _messageId++;
    message['id'] = id;
    final completer = Completer<Map<String, dynamic>>();
    _messageCompleters[id] = completer;
    sendMessage(message);
    return completer.future.timeout(const Duration(seconds: 10));
  }

  void sendMessage(Map<String, dynamic> message) {
    _channel?.sink.add(jsonEncode(message));
  }

  Future<List<Entity>> fetchStates() async {
    final response = await sendMessageWithResponse({
      'type': 'get_states',
    });
    final List<dynamic> result = response['result'] as List<dynamic>? ?? [];
    return result.map((e) => Entity.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> subscribeEvents({String? eventType}) async {
    final msg = <String, dynamic>{'type': 'subscribe_events'};
    if (eventType != null) msg['event_type'] = eventType;
    await sendMessageWithResponse(msg);
  }

  Future<void> callService(Map<String, dynamic> serviceData) async {
    await sendMessageWithResponse({
      'type': 'call_service',
      ...serviceData,
    });
  }

  Future<void> renderTemplate(String template) async {
    await sendMessageWithResponse({
      'type': 'render_template',
      'template': template,
    });
  }

  void disconnect() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _channel?.sink.close();
    _connectionState = ConnectionState.disconnected;
    _connectionStateController.add(_connectionState);
  }

  void dispose() {
    disconnect();
    authManager.removeListener(_onAuthChange);
    _stateController.close();
    _eventController.close();
    _connectionStateController.close();
  }
}
