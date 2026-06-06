import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ovyon_mobile/api/auth/auth_manager.dart';
import 'package:ovyon_mobile/api/models/server.dart';
import '../../helpers/mocks.dart';

void main() {
  late SharedPreferences prefs;
  late MockSecureStorage secureStorage;
  late AuthManager authManager;

  setUp(() {
    prefs = createMockPrefs();
    secureStorage = MockSecureStorage();
    authManager = AuthManager(secureStorage: secureStorage, prefs: prefs);
  });

  group('AuthManager', () {
    test('starts not logged in', () {
      expect(authManager.isLoggedIn, false);
      expect(authManager.hasServers, false);
      expect(authManager.server, isNull);
    });

    test('saveServer persists server and notifies', () async {
      var notified = false;
      authManager.addListener(() => notified = true);

      final server = ServerConnection(
        id: 'test-id',
        name: 'Test Server',
        host: '192.168.1.100',
        port: 8123,
        accessToken: 'test-token',
      );

      await authManager.saveServer(server);

      expect(authManager.isLoggedIn, true);
      expect(authManager.hasServers, true);
      expect(authManager.server!.host, '192.168.1.100');
      expect(notified, true);
    });

    test('loadServer restores from prefs', () async {
      final server = ServerConnection(
        id: 'test-id',
        name: 'Test Server',
        host: '192.168.1.100',
        port: 8123,
        accessToken: 'test-token',
      );
      await authManager.saveServer(server);

      final authManager2 = AuthManager(secureStorage: secureStorage, prefs: prefs);
      await authManager2.loadServer();

      expect(authManager2.isLoggedIn, true);
      expect(authManager2.server!.name, 'Test Server');
    });

    test('setAccessToken updates token', () async {
      final server = ServerConnection(
        id: 'test-id',
        name: 'Test',
        host: 'localhost', port: 8123,
        accessToken: 'old-token',
      );
      await authManager.saveServer(server);

      await authManager.setAccessToken('new-token');

      expect(authManager.server!.accessToken, 'new-token');
      final stored = await secureStorage.read(key: 'access_token');
      expect(stored, 'new-token');
    });

    test('logout clears everything', () async {
      final server = ServerConnection(
        id: 'test-id', name: 'Test', host: 'localhost', port: 8123, accessToken: 'tok',
      );
      await authManager.saveServer(server);
      await authManager.logout();

      expect(authManager.isLoggedIn, false);
      expect(authManager.server, isNull);
    });

    test('clearAccessToken removes token only', () async {
      final server = ServerConnection(
        id: 'test-id', name: 'Test', host: 'localhost', port: 8123, accessToken: 'tok',
      );
      await authManager.saveServer(server);

      final result = await authManager.clearAccessToken();

      expect(result, true);
      expect(authManager.server!.accessToken, isNull);
      expect(authManager.hasServers, true);
    });
  });
}
