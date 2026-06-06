import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';

class LightControl extends ConsumerWidget {
  final Entity entity;

  const LightControl({super.key, required this.entity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brightness = entity.attr<int>('brightness') ?? 255;
    final isOn = entity.isOn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Switch(
              value: isOn,
              onChanged: (value) {
                ref.read(restClientProvider).callEntityService(
                      'light',
                      value ? 'turn_on' : 'turn_off',
                      entity.entityId,
                    );
              },
            ),
            const SizedBox(width: 8),
            Text(
              isOn ? 'Allumée' : 'Éteinte',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        if (!entity.attributes.containsKey('brightness'))
          const SizedBox.shrink(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.light_mode_outlined, size: 18, color: theme.colorScheme.onSurfaceVariant),
              Expanded(
                child: Slider(
                  value: brightness.toDouble(),
                  min: 0,
                  max: 255,
                  onChanged: isOn
                      ? (value) {
                          ref.read(restClientProvider).callEntityService(
                                'light',
                                'turn_on',
                                entity.entityId,
                                extra: {'brightness': value.toInt()},
                              );
                        }
                      : null,
                ),
              ),
              Icon(Icons.light_mode, size: 18, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
        if (entity.attributes.containsKey('color_temp') ||
            entity.attributes.containsKey('rgb_color') ||
            entity.attributes.containsKey('hs_color'))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(Icons.palette_outlined, size: 18, color: theme.colorScheme.onSurfaceVariant),
                Expanded(
                  child: Slider(
                    value: (entity.attr<int>('color_temp') ?? 400).toDouble(),
                    min: 153,
                    max: 500,
                    onChanged: isOn
                        ? (value) {
                            ref.read(restClientProvider).callEntityService(
                                  'light',
                                  'turn_on',
                                  entity.entityId,
                                  extra: {'color_temp': value.toInt()},
                                );
                          }
                        : null,
                  ),
                ),
                Icon(Icons.palette, size: 18, color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
      ],
    );
  }
}
