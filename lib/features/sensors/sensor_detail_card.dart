import 'package:flutter/material.dart';
import 'package:ovyon_mobile/api/models/entity.dart';

class SensorDetailCard extends StatelessWidget {
  final Entity entity;

  const SensorDetailCard({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = entity.attributes['unit_of_measurement']?.toString() ?? '';
    final stateClass = entity.attributes['device_class']?.toString();
    final numericValue = entity.numericState;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (stateClass != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Icon(
                  _deviceClassIcon(stateClass),
                  size: 48,
                  color: _deviceClassColor(stateClass, entity, theme),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entity.state,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (unit.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 4),
                    child: Text(
                      unit,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            if (numericValue > 0) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: _buildGauge(theme, numericValue, unit, stateClass),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              entity.friendlyName ?? entity.entityId,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGauge(ThemeData theme, double value, String unit, String? stateClass) {
    final maxValue = _maxValueFor(stateClass);
    final fraction = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: CircularProgressIndicator(
            value: fraction,
            strokeWidth: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(
              _gaugeColor(fraction, theme),
            ),
          ),
        ),
        Text(
          '${value.toStringAsFixed(1)}',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Color _gaugeColor(double fraction, ThemeData theme) {
    if (fraction < 0.4) return Colors.green;
    if (fraction < 0.75) return Colors.orange;
    return Colors.red;
  }

  double _maxValueFor(String? deviceClass) {
    switch (deviceClass) {
      case 'humidity':
        return 100;
      case 'temperature':
        return 50;
      case 'pressure':
        return 1100;
      case 'battery':
        return 100;
      case 'illuminance':
        return 1000;
      case 'power':
        return 5000;
      case 'energy':
        return 10000;
      default:
        return 100;
    }
  }

  IconData _deviceClassIcon(String deviceClass) {
    switch (deviceClass) {
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.water_drop;
      case 'pressure':
        return Icons.speed;
      case 'battery':
        return Icons.battery_full;
      case 'illuminance':
        return Icons.light_mode;
      case 'power':
        return Icons.bolt;
      case 'energy':
        return Icons.electric_bolt;
      case 'door':
        return Icons.door_front_door_outlined;
      case 'window':
        return Icons.window;
      case 'motion':
        return Icons.directions_walk;
      case 'gas':
        return Icons.local_fire_department;
      case 'smoke':
        return Icons.smoke_free;
      case 'moisture':
        return Icons.water;
      case 'lock':
        return Icons.lock_outline;
      default:
        return Icons.sensors;
    }
  }

  Color _deviceClassColor(String deviceClass, Entity entity, ThemeData theme) {
    if (deviceClass == 'temperature') {
      final temp = entity.numericState;
      if (temp > 35) return Colors.red;
      if (temp < 10) return Colors.blue;
      return Colors.orange;
    }
    if (deviceClass == 'humidity') {
      final hum = entity.numericState;
      if (hum > 70) return Colors.blue;
      if (hum < 30) return Colors.orange;
      return Colors.green;
    }
    if (deviceClass == 'battery') {
      final bat = entity.numericState;
      if (bat < 20) return Colors.red;
      if (bat < 50) return Colors.orange;
      return Colors.green;
    }
    if (entity.isOn) return Colors.green;
    return theme.colorScheme.primary;
  }
}
