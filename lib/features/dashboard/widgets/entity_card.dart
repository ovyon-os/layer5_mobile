import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/core/utils/extensions.dart';

class EntityCard extends StatelessWidget {
  final Entity entity;

  const EntityCard({super.key, required this.entity});

  IconData _icon() {
    final icon = entity.icon;
    if (icon != null) {
      final name = icon.replaceFirst('mdi:', '');
      switch (name) {
        case 'light':
        case 'lightbulb':
          return Icons.lightbulb_outline;
        case 'switch':
          return Icons.toggle_on_outlined;
        case 'sensor':
          return Icons.sensors;
        case 'motion':
        case 'motion-sensor':
          return Icons.directions_walk;
        case 'thermometer':
          return Icons.thermostat;
        case 'lock':
          return Icons.lock_outline;
        case 'door':
        case 'door-closed':
          return Icons.door_front_door_outlined;
        case 'window':
        case 'window-closed':
          return Icons.window;
        case 'fan':
          return Icons.air;
        case 'climate':
        case 'weather':
          return Icons.ac_unit;
        case 'camera':
          return Icons.videocam_outlined;
        case 'speaker':
        case 'speaker-wireless':
          return Icons.speaker;
        case 'remote':
          return Icons.remote_press_outlined;
        default:
          return Icons.circle_outlined;
      }
    }
    switch (entity.domain) {
      case 'light':
        return Icons.lightbulb_outline;
      case 'switch':
        return Icons.toggle_on_outlined;
      case 'sensor':
        return Icons.sensors;
      case 'binary_sensor':
        return entity.isOn ? Icons.check_circle : Icons.circle_outlined;
      case 'cover':
        return Icons.blinds;
      case 'lock':
        return Icons.lock_outline;
      case 'climate':
        return Icons.thermostat;
      case 'fan':
        return Icons.air;
      case 'media_player':
        return Icons.speaker;
      case 'camera':
        return Icons.videocam_outlined;
      case 'vacuum':
        return Icons.radar;
      default:
        return Icons.circle_outlined;
    }
  }

  Color _stateColor(ThemeData theme) {
    if (!entity.isAvailable) return theme.colorScheme.error;
    if (entity.isOn) return theme.colorScheme.primary;
    return theme.colorScheme.onSurfaceVariant;
  }

  String _stateLabel() {
    if (!entity.isAvailable) return 'Offline';
    if (entity.isOn) return 'On';
    if (entity.domain == 'sensor') {
      final unit = entity.attributes['unit_of_measurement']?.toString() ?? '';
      return '${entity.state}$unit';
    }
    if (entity.domain == 'binary_sensor') {
      return entity.state == 'on' ? 'Open' : 'Closed';
    }
    return entity.state;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/devices/${entity.entityId}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _stateColor(theme).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _icon(),
                      size: 20,
                      color: _stateColor(theme),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entity.isAvailable ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                entity.friendlyName ?? entity.entityId.toEntityLabel(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _stateLabel(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _stateColor(theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
