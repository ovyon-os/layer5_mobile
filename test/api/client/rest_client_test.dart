import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ovyon_mobile/api/auth/auth_manager.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/api/models/server.dart';
import '../../helpers/mocks.dart';

class MockHttpClient extends http.BaseClient {
  final Map<String, http.Response> _responses = {};
  final List<String> _requestUrls = [];

  void expect(String url, http.Response response) {
    _responses[url] = response;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    _requestUrls.add(request.url.toString());
    final response = _responses[request.url.toString()] ??
        http.Response('Not Found', 404);
    return Future.value(http.StreamedResponse(
      http.ByteStream.fromBytes(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    ));
  }

  String get lastUrl => _requestUrls.last;
}

void main() {
  late SharedPreferences prefs;
  late MockSecureStorage secureStorage;
  late AuthManager authManager;
  late MockHttpClient mockHttp;
  late RestClient restClient;

  setUp(() async {
    prefs = createMockPrefs();
    secureStorage = MockSecureStorage();
    authManager = AuthManager(secureStorage: secureStorage, prefs: prefs);

    final server = ServerConnection(
      id: 'test', name: 'Test', host: 'localhost', port: 8123,
      accessToken: 'tok',
    );
    await authManager.saveServer(server);

    mockHttp = MockHttpClient();
    restClient = RestClient(authManager: authManager);
  });

  group('RestClient', () {
    test('getStates returns list of entities', () async {
      mockHttp.expect(
        'http://localhost:8123/api/states',
        http.Response('[{"entity_id":"light.test","state":"on","attributes":{'
            '"friendly_name":"Test Light"},"last_changed":"","last_updated":""}]',
            200),
      );

      final states = await restClient.getStates();

      expect(states, hasLength(1));
      expect(states.first.entityId, 'light.test');
      expect(states.first.friendlyName, 'Test Light');
    });

    test('getState returns single entity', () async {
      mockHttp.expect(
        'http://localhost:8123/api/states/light.test',
        http.Response('{"entity_id":"light.test","state":"on",'
            '"attributes":{},"last_changed":"","last_updated":""}',
            200),
      );

      final entity = await restClient.getState('light.test');

      expect(entity.entityId, 'light.test');
      expect(entity.isOn, true);
    });

    test('callService sends POST to correct endpoint', () async {
      mockHttp.expect(
        'http://localhost:8123/api/services/light/turn_on',
        http.Response('[]', 200),
      );

      await restClient.callService('light', 'turn_on', {'entity_id': 'light.test'});

      expect(mockHttp.lastUrl, 'http://localhost:8123/api/services/light/turn_on');
    });

    test('getConfig returns config map', () async {
      mockHttp.expect(
        'http://localhost:8123/api/config',
        http.Response('{"version":"2026.6.1","location_name":"Home"}', 200),
      );

      final config = await restClient.getConfig();

      expect(config['version'], '2026.6.1');
      expect(config['location_name'], 'Home');
    });

    test('validateToken returns true on 200', () async {
      mockHttp.expect(
        'http://localhost:8123/api/',
        http.Response('{"message":"API running."}', 200),
      );

      final valid = await restClient.validateToken();

      expect(valid, true);
    });

    test('validateToken returns false on non-200', () async {
      mockHttp.expect(
        'http://localhost:8123/api/',
        http.Response('Unauthorized', 401),
      );

      final valid = await restClient.validateToken();

      expect(valid, false);
    });
  });
}
