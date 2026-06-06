import 'package:flutter/material.dart';

class NotificationListScreen extends StatelessWidget {
  const NotificationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final notifications = [
      _NotificationData(
        icon: Icons.door_front_door_outlined,
        title: 'Porte d\'entrée ouverte',
        subtitle: 'La porte d\'entrée est ouverte depuis 5 minutes',
        time: 'Il y a 2 min',
        type: _NotificationType.warning,
      ),
      _NotificationData(
        icon: Icons.thermostat,
        title: 'Température du salon',
        subtitle: '21.5°C - Température stable',
        time: 'Il y a 10 min',
        type: _NotificationType.info,
      ),
      _NotificationData(
        icon: Icons.videocam_outlined,
        title: 'Mouvement détecté',
        subtitle: 'Caméra entrée - mouvement détecté',
        time: 'Il y a 15 min',
        type: _NotificationType.alert,
      ),
      _NotificationData(
        icon: Icons.system_update,
        title: 'Mise à jour disponible',
        subtitle: 'Nouvelle version du firmware disponible',
        time: 'Il y a 1 h',
        type: _NotificationType.info,
      ),
      _NotificationData(
        icon: Icons.battery_alert,
        title: 'Batterie faible',
        subtitle: 'Capteur salon - batterie à 15%',
        time: 'Il y a 2 h',
        type: _NotificationType.warning,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {},
          ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune notification',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = notifications[i];
                Color iconColor;
                switch (n.type) {
                  case _NotificationType.warning:
                    iconColor = Colors.orange;
                    break;
                  case _NotificationType.alert:
                    iconColor = Colors.red;
                    break;
                  case _NotificationType.info:
                    iconColor = theme.colorScheme.primary;
                    break;
                }

                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(n.icon, color: iconColor, size: 20),
                  ),
                  title: Text(n.title),
                  subtitle: Text(n.subtitle),
                  trailing: Text(
                    n.time,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () {},
                );
              },
            ),
    );
  }
}

enum _NotificationType { info, warning, alert }

class _NotificationData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final _NotificationType type;

  const _NotificationData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
  });
}
