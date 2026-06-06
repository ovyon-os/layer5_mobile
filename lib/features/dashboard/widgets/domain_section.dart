import 'package:flutter/material.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/features/dashboard/widgets/entity_card.dart';

class DomainSection extends StatelessWidget {
  final String domain;
  final List<Entity> entities;

  const DomainSection({
    super.key,
    required this.domain,
    required this.entities,
  });

  IconData _domainIcon() {
    switch (domain) {
      case 'light':
        return Icons.lightbulb_outline;
      case 'switch':
        return Icons.toggle_on_outlined;
      case 'sensor':
        return Icons.sensors;
      case 'binary_sensor':
        return Icons.check_circle_outline;
      case 'cover':
        return Icons.blinds;
      case 'lock':
        return Icons.lock_outline;
      case 'climate':
        return Icons.thermostat;
      case 'media_player':
        return Icons.speaker;
      default:
        return Icons.devices;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(_domainIcon(), size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                domain.replaceAll('_', ' ').toUpperCase(),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entities.map((e) {
              return SizedBox(
                width: (_cardWidth(context) - 32) / 2,
                child: EntityCard(entity: e),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  double _cardWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 600) return width.clamp(600, 800);
    return width;
  }
}
