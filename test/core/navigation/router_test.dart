import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/api/auth/auth_manager.dart';
import 'package:ovyon_mobile/api/models/server.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import '../../helpers/mocks.dart';

void main() {
  group('Router redirects', () {
    late MockSecureStorage secureStorage;

    setUp(() {
      secureStorage = MockSecureStorage();
    });

    testWidgets('shows welcome when not logged in', (tester) async {
      final prefs = createMockPrefs();
      final auth = AuthManager(secureStorage: secureStorage, prefs: prefs);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            secureStorageProvider.overrideWithValue(secureStorage),
            authManagerProvider.overrideWithValue(auth),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/dashboard',
              redirect: (context, state) {
                final isLoggedIn = auth.isLoggedIn;
                final isLoggingIn = state.matchedLocation == '/welcome' ||
                    state.matchedLocation == '/discover' ||
                    state.matchedLocation.startsWith('/login');
                if (!isLoggedIn && !isLoggingIn) return '/welcome';
                if (isLoggedIn && isLoggingIn) return '/dashboard';
                return null;
              },
              routes: [
                GoRoute(path: '/welcome', builder: (_, __) => const Scaffold(body: Text('Welcome'))),
                GoRoute(path: '/dashboard', builder: (_, __) => const Scaffold(body: Text('Dashboard'))),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Welcome'), findsOneWidget);
    });

    testWidgets('shows dashboard when logged in', (tester) async {
      final prefs = createMockPrefs();
      final auth = AuthManager(secureStorage: secureStorage, prefs: prefs);

      await auth.saveServer(ServerConnection(
        id: 'test',
        name: 'Test',
        host: 'localhost',
        port: 8123,
        accessToken: 'test-token',
      ));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            secureStorageProvider.overrideWithValue(secureStorage),
            authManagerProvider.overrideWithValue(auth),
          ],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/welcome',
              redirect: (context, state) {
                final isLoggedIn = auth.isLoggedIn;
                final isLoggingIn = state.matchedLocation == '/welcome' ||
                    state.matchedLocation == '/discover' ||
                    state.matchedLocation.startsWith('/login');
                if (!isLoggedIn && !isLoggingIn) return '/welcome';
                if (isLoggedIn && isLoggingIn) return '/dashboard';
                return null;
              },
              routes: [
                GoRoute(path: '/welcome', builder: (_, __) => const Scaffold(body: Text('Welcome'))),
                GoRoute(path: '/dashboard', builder: (_, __) => const Scaffold(body: Text('Dashboard'))),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
