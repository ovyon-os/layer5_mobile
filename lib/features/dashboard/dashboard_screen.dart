import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/api/models/entity.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/api/client/websocket_client.dart' as ws;
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/features/dashboard/widgets/domain_section.dart';

final entitiesProvider = FutureProvider<List<Entity>>((ref) async {
  final client = ref.watch(restClientProvider);
  return client.getStates();
});

final groupedEntitiesProvider = Provider<Map<String, List<Entity>>>((ref) {
  final entities = ref.watch(entitiesProvider).valueOrNull ?? [];
  return Entity.groupByDomain(entities);
});

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _connectWebSocket();
  }

  Future<void> _connectWebSocket() async {
    final wsClient = ref.read(webSocketClientProvider);
    await Future.delayed(const Duration(milliseconds: 500));
    wsClient.connect();
    wsClient.subscribeEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = ref.watch(groupedEntitiesProvider);

    final domainOrder = [
      'light', 'switch', 'sensor', 'binary_sensor', 'cover',
      'lock', 'climate', 'fan', 'media_player', 'camera', 'vacuum',
    ];

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text('OVYON'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () => setState(() => _showSearch = !_showSearch),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(entitiesProvider);
        },
        child: groups.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _buildEntityList(theme, groups, domainOrder),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/assist'),
        child: const Icon(Icons.mic_outlined),
      ),
    );
  }

  Widget _buildEntityList(
    ThemeData theme,
    Map<String, List<Entity>> groups,
    List<String> domainOrder,
  ) {
    final query = _searchController.text.toLowerCase();

    return ListView(
      padding: const EdgeInsets.only(bottom: 80),
      children: [
        if (groups.containsKey('update'))
          _buildUpdateBanner(theme, groups['update']!),
        for (final domain in domainOrder)
          if (groups.containsKey(domain))
            _buildDomainSection(domain, groups[domain]!, query),
        for (final domain in groups.keys)
          if (!domainOrder.contains(domain))
            _buildDomainSection(domain, groups[domain]!, query),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(Icons.devices_other, size: 64, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(height: 16),
                Text(
                  'Aucun appareil trouvé',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildUpdateBanner(ThemeData theme, List<Entity> updates) {
    final pending = updates.where((e) => e.state == 'on').length;
    if (pending == 0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.system_update, color: theme.colorScheme.tertiary),
          const SizedBox(width: 12),
          Expanded(
            child: Text('$pending mise${pending > 1 ? 's' : ''} à jour disponible'),
          ),
        ],
      ),
    );
  }

  Widget _buildDomainSection(String domain, List<Entity> entities, String query) {
    final filtered = query.isEmpty
        ? entities
        : entities
            .where((e) =>
                (e.friendlyName ?? '').toLowerCase().contains(query) ||
                e.entityId.toLowerCase().contains(query))
            .toList();
    if (filtered.isEmpty) return const SizedBox.shrink();
    return DomainSection(domain: domain, entities: filtered);
  }
}
