import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/core/di/providers.dart';

class ClimateControl extends ConsumerWidget {
  final Entity entity;

  const ClimateControl({super.key, required this.entity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentTemp = entity.attr<double>('current_temperature');
    final targetTemp = entity.attr<double>('temperature');
    final hvacMode = entity.attr<String>('hvac_mode') ?? 'off';
    final minTemp = entity.attr<double>('min_temp') ?? 16;
    final maxTemp = entity.attr<double>('max_temp') ?? 30;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Température actuelle', style: theme.textTheme.bodySmall),
                  if (currentTemp != null)
                    Text(
                      '${currentTemp.toStringAsFixed(1)}°',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            Chip(
              label: Text(_hvacLabel(hvacMode)),
              backgroundColor: hvacMode != 'off'
                  ? theme.colorScheme.primaryContainer
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (targetTemp != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Température cible', style: theme.textTheme.bodySmall),
              Slider(
                value: targetTemp,
                min: minTemp,
                max: maxTemp,
                divisions: ((maxTemp - minTemp) * 2).toInt(),
                label: '${targetTemp.toStringAsFixed(1)}°',
                onChanged: (value) {
                  ref.read(restClientProvider).callEntityService(
                        'climate',
                        'set_temperature',
                        entity.entityId,
                        extra: {'temperature': value},
                      );
                },
              ),
            ],
          ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: ['off', 'heat', 'cool', 'heat_cool', 'auto', 'fan_only', 'dry']
                .map((mode) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(_hvacIcon(mode)),
                        selected: hvacMode == mode,
                        onSelected: (_) {
                          ref.read(restClientProvider).callEntityService(
                                'climate',
                                'set_hvac_mode',
                                entity.entityId,
                                extra: {'hvac_mode': mode},
                              );
                        },
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  String _hvacLabel(String mode) {
    switch (mode) {
      case 'off':
        return 'Arrêt';
      case 'heat':
        return 'Chauffage';
      case 'cool':
        return 'Climatisation';
      case 'heat_cool':
        return 'Auto';
      case 'auto':
        return 'Auto';
      case 'fan_only':
        return 'Ventilation';
      case 'dry':
        return 'Déshumidification';
      default:
        return mode;
    }
  }

  String _hvacIcon(String mode) {
    switch (mode) {
      case 'off':
        return '⏻ Off';
      case 'heat':
        return '🔥 Chauffage';
      case 'cool':
        return '❄️ Climatisation';
      case 'heat_cool':
        return '🌀 Auto';
      case 'auto':
        return '🤖 Auto';
      case 'fan_only':
        return '💨 Ventilation';
      case 'dry':
        return '💧 Déshumi.';
      default:
        return mode;
    }
  }
}
