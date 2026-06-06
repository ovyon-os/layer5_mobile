import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/features/onboarding/welcome_screen.dart';

void main() {
  group('WelcomeScreen', () {
    testWidgets('displays title and buttons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const WelcomeScreen(),
          routes: {
            '/discover': (_) => const Scaffold(body: Text('Discover')),
            '/login': (_) => const Scaffold(body: Text('Login')),
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('OVYON'), findsOneWidget);
      expect(find.text('Découvrir un serveur'), findsOneWidget);
      expect(find.text('Configurer manuellement'), findsOneWidget);
    });

    testWidgets('navigates to discover on button tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const WelcomeScreen(),
          routes: {
            '/discover': (_) => const Scaffold(body: Text('Discover')),
            '/login': (_) => const Scaffold(body: Text('Login')),
          },
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Découvrir un serveur'));
      await tester.pumpAndSettle();

      expect(find.text('Discover'), findsOneWidget);
    });

    testWidgets('navigates to login on manual config tap', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const WelcomeScreen(),
          routes: {
            '/discover': (_) => const Scaffold(body: Text('Discover')),
            '/login': (_) => const Scaffold(body: Text('Login')),
          },
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Configurer manuellement'));
      await tester.pumpAndSettle();

      expect(find.text('Login'), findsOneWidget);
    });
  });
}
