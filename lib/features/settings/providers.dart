import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ovyon_mobile/core/di/providers.dart';

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(sharedPreferencesProvider));
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences _prefs;
  ThemeModeNotifier(this._prefs) : super(_loadThemeMode(_prefs));

  static ThemeMode _loadThemeMode(SharedPreferences prefs) {
    final index = prefs.getInt('theme_mode');
    if (index == null) return ThemeMode.system;
    return ThemeMode.values[index];
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    _prefs.setInt('theme_mode', mode.index);
  }

  void toggleTheme() {
    if (state == ThemeMode.dark) {
      setThemeMode(ThemeMode.light);
    } else if (state == ThemeMode.light) {
      setThemeMode(ThemeMode.system);
    } else {
      setThemeMode(ThemeMode.dark);
    }
  }
}

final notificationEnabledProvider = StateProvider<bool>((ref) => true);
final assistLanguageProvider = StateProvider<String>((ref) => 'en');
