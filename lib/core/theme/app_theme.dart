import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';

class AppTheme {
  AppTheme._();

  // OVYON brand colors
  static const Color primary = Color(0xFF6750A4);
  static const Color secondary = Color(0xFF625B71);
  static const Color tertiary = Color(0xFF7D5260);
  static const Color surface = Color(0xFFFFFBFE);
  static const Color onSurface = Color(0xFF1C1B1F);
  static const Color error = Color(0xFFB3261E);

  static ThemeData light = FlexThemeData.light(
    scheme: FlexScheme.blueM3,
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 20,
    appBarStyle: FlexAppBarStyle.surface,
    bottomAppBarElevation: 2,
    useMaterial3: true,
    swapLegacyOnMaterial3: true,
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    fontFamily: 'SF Pro Display',
  );

  static ThemeData dark = FlexThemeData.dark(
    scheme: FlexScheme.blueM3,
    surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
    blendLevel: 20,
    appBarStyle: FlexAppBarStyle.surface,
    bottomAppBarElevation: 2,
    useMaterial3: true,
    swapLegacyOnMaterial3: true,
    visualDensity: FlexColorScheme.comfortablePlatformDensity,
    fontFamily: 'SF Pro Display',
  );
}
