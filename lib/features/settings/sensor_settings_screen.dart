import 'package:flutter/material.dart';

class SensorSettingsScreen extends StatelessWidget {
  const SensorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Capteurs')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Gestion des capteurs',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Configurez le comportement des capteurs connectés à votre serveur OVYON.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Température'),
                  subtitle: const Text('Afficher les capteurs de température'),
                  value: true,
                  onChanged: (_) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Humidité'),
                  subtitle: const Text('Afficher les capteurs d\'humidité'),
                  value: true,
                  onChanged: (_) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Mouvement'),
                  subtitle: const Text('Afficher les détecteurs de mouvement'),
                  value: true,
                  onChanged: (_) {},
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Luminosité'),
                  subtitle: const Text('Afficher les capteurs de luminosité'),
                  value: true,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
