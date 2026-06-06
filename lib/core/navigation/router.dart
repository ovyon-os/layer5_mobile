import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/features/onboarding/welcome_screen.dart';
import 'package:ovyon_mobile/features/onboarding/server_discovery_screen.dart';
import 'package:ovyon_mobile/features/dashboard/dashboard_screen.dart';
import 'package:ovyon_mobile/features/assist/assist_screen.dart';
import 'package:ovyon_mobile/features/devices/device_detail_screen.dart';
import 'package:ovyon_mobile/features/settings/settings_screen.dart';
import 'package:ovyon_mobile/features/settings/server_settings_screen.dart';
import 'package:ovyon_mobile/features/settings/sensor_settings_screen.dart';
import 'package:ovyon_mobile/features/settings/notification_settings_screen.dart';
import 'package:ovyon_mobile/features/settings/appearance_screen.dart';
import 'package:ovyon_mobile/features/settings/about_screen.dart';
import 'package:ovyon_mobile/features/notifications/notification_list_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authManagerProvider);

  return GoRouter(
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
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/discover',
        name: 'discover',
        builder: (_, __) => const ServerDiscoveryScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const Scaffold(body: Center(child: Text('Login'))),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/assist',
        name: 'assist',
        builder: (_, __) => const AssistScreen(),
      ),
      GoRoute(
        path: '/devices/:entityId',
        name: 'deviceDetail',
        builder: (_, state) => DeviceDetailScreen(
          entityId: state.pathParameters['entityId']!,
        ),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/settings/server',
        name: 'serverSettings',
        builder: (_, __) => const ServerSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/sensors',
        name: 'sensorSettings',
        builder: (_, __) => const SensorSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/notifications',
        name: 'notificationSettings',
        builder: (_, __) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/appearance',
        name: 'appearanceSettings',
        builder: (_, __) => const AppearanceScreen(),
      ),
      GoRoute(
        path: '/settings/about',
        name: 'about',
        builder: (_, __) => const AboutScreen(),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (_, __) => const NotificationListScreen(),
      ),
    ],
  );
});
