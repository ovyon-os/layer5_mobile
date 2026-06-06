import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/api/client/websocket_client.dart';
import 'package:ovyon_mobile/api/auth/auth_manager.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main');
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final restClientProvider = Provider<RestClient>((ref) {
  final auth = ref.watch(authManagerProvider);
  return RestClient(authManager: auth);
});

final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  final auth = ref.watch(authManagerProvider);
  return WebSocketClient(authManager: auth);
});

final authManagerProvider = Provider<AuthManager>((ref) {
  return AuthManager(
    secureStorage: ref.watch(secureStorageProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  );
});
