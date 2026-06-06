import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/core/utils/extensions.dart';
import 'package:ovyon_mobile/features/devices/controls/light_control.dart';
import 'package:ovyon_mobile/features/devices/controls/climate_control.dart';
import 'package:ovyon_mobile/features/sensors/sensor_detail_card.dart';
import 'package:ovyon_mobile/features/sensors/sensor_history_graph.dart';

final deviceDetailProvider = FutureProvider.family<Entity, String>((ref, entityId) async {
  final client = ref.watch(restClientProvider);
  return client.getState(entityId);
});

class DeviceDetailScreen extends ConsumerWidget {
  final String entityId;

  const DeviceDetailScreen({super.key, required this.entityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final entityAsync = ref.watch(deviceDetailProvider(entityId));

    return entityAsync.when(
      data: (entity) => Scaffold(
        appBar: AppBar(
          title: Text(entity.friendlyName ?? entityId.toEntityLabel()),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(entity, theme),
              const SizedBox(height: 16),
              _buildControlPanel(entity, ref, theme),
              const SizedBox(height: 16),
              _buildAttributes(entity, theme),
              const SizedBox(height: 16),
              if (entity.domain == 'sensor')
                SensorHistoryGraph(
                  entity: entity,
                  dataPoints: _mockHistoryData(entity),
                ),
              const SizedBox(height: 16),
              _buildHistorySection(entity, theme),
            ],
          ),
        ),
      ),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(Entity entity, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.devices,
                size: 28,
                color: entity.isOn
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entity.friendlyName ?? entity.entityId.toEntityLabel(),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    entity.domainLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: entity.isAvailable ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    entity.isAvailable ? 'En ligne' : 'Hors ligne',
                    style: TextStyle(
                      fontSize: 12,
                      color: entity.isAvailable ? Colors.green : Colors.red,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mis à jour: ${entity.lastUpdated.timeAgo}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlPanel(Entity entity, WidgetRef ref, ThemeData theme) {
    switch (entity.domain) {
      case 'light':
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LightControl(entity: entity),
          ),
        );
      case 'switch':
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SwitchListTile(
              title: const Text('Activer/Désactiver'),
              value: entity.isOn,
              onChanged: (value) {
                ref.read(restClientProvider).callEntityService(
                      'switch',
                      value ? 'turn_on' : 'turn_off',
                      entity.entityId,
                    );
              },
            ),
          ),
        );
      case 'climate':
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ClimateControl(entity: entity),
          ),
        );
      case 'sensor':
        return SensorDetailCard(entity: entity);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAttributes(Entity entity, ThemeData theme) {
    final displayed = <String, dynamic>{};
    for (final entry in entity.attributes.entries) {
      if (entry.key == 'friendly_name' || entry.key == 'icon') continue;
      displayed[entry.key] = entry.value;
    }
    if (displayed.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attributs', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ...displayed.entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 140,
                        child: Text(
                          e.key.replaceAll('_', ' '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${e.value}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(Entity entity, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historique', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.schedule, size: 20, color: theme.colorScheme.onSurfaceVariant),
              title: const Text('Dernier changement'),
              trailing: Text(entity.lastChanged.timeAgo),
            ),
            ListTile(
              leading: Icon(Icons.update, size: 20, color: theme.colorScheme.onSurfaceVariant),
              title: const Text('Dernière mise à jour'),
              trailing: Text(entity.lastUpdated.timeAgo),
            ),
          ],
        ),
      ),
    );
  }

  List<HistoryDataPoint> _mockHistoryData(Entity entity) {
    final now = DateTime.now();
    final baseValue = entity.numericState;
    return List.generate(20, (i) {
      final variance = (i % 5 - 2) * 0.2;
      return HistoryDataPoint(
        timestamp: now.subtract(Duration(minutes: (20 - i) * 5)),
        value: (baseValue + variance).clamp(0, double.infinity),
      );
    });
  }
}
