import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/features/settings/appearance_screen.dart';
import '../../helpers/mocks.dart';

void main() {
  group('AppearanceScreen', () {
    testWidgets('displays theme options', (tester) async {
      final prefs = createMockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: AppearanceScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Apparence'), findsOneWidget);
      expect(find.text('Clair'), findsOneWidget);
      expect(find.text('Sombre'), findsOneWidget);
      expect(find.text('Système'), findsOneWidget);
    });

    testWidgets('switches theme on radio tap', (tester) async {
      final prefs = createMockPrefs();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: AppearanceScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final darkRadio = find.text('Sombre');
      await tester.tap(darkRadio);
      await tester.pumpAndSettle();

      expect(prefs.getInt('theme_mode'), ThemeMode.dark.index);
    });
  });
}
