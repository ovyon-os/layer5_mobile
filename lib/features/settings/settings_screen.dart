import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _section(theme, 'Général', [
            _tile(
              icon: Icons.dns_outlined,
              title: 'Serveur',
              subtitle: 'Configurer la connexion au serveur',
              onTap: () => context.push('/settings/server'),
            ),
            _tile(
              icon: Icons.palette_outlined,
              title: 'Apparence',
              subtitle: 'Thème et mise en page',
              onTap: () => context.push('/settings/appearance'),
            ),
          ]),
          _section(theme, 'Notifications', [
            _tile(
              icon: Icons.notifications_outlined,
              title: 'Gestion des notifications',
              subtitle: 'Push, rappels et alertes',
              onTap: () => context.push('/settings/notifications'),
            ),
          ]),
          _section(theme, 'Appareils', [
            _tile(
              icon: Icons.sensors,
              title: 'Capteurs',
              subtitle: 'Configuration des capteurs',
              onTap: () => context.push('/settings/sensors'),
            ),
          ]),
          _section(theme, 'Informations', [
            _tile(
              icon: Icons.info_outline,
              title: 'À propos',
              subtitle: 'Version et informations légales',
              onTap: () => context.push('/settings/about'),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _section(ThemeData theme, String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
