import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ovyon_mobile/api/models/server.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/core/di/providers.dart';

class ServerDiscoveryScreen extends ConsumerStatefulWidget {
  const ServerDiscoveryScreen({super.key});

  @override
  ConsumerState<ServerDiscoveryScreen> createState() => _ServerDiscoveryScreenState();
}

class _ServerDiscoveryScreenState extends ConsumerState<ServerDiscoveryScreen> {
  final _hostController = TextEditingController(text: 'homeassistant.local');
  final _portController = TextEditingController(text: '8123');
  final _tokenController = TextEditingController();
  List<DiscoveredServer> _discovered = [];
  bool _isScanning = false;
  bool _isConnecting = false;

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _discover() async {
    setState(() => _isScanning = true);
    final results = <DiscoveredServer>[];

    // Probe common addresses
    final hosts = [
      'homeassistant.local',
      'hassio.local',
      'ovyon.local',
      ...['192.168.1', '192.168.0', '10.0.0', '172.16.0'],
    ];

    for (final subnet in hosts) {
      if (subnet.contains('.')) {
        final host = subnet.contains(':')
            ? subnet
            : subnet;
        final server = await ref.read(restClientProvider).probeServer(host, 8123);
        if (server != null && !results.any((s) => s.host == server.host)) {
          results.add(server);
        }
      }
    }
    // For simplicity, add manual probe
    final manualHost = _hostController.text.trim();
    if (manualHost.isNotEmpty) {
      final port = int.tryParse(_portController.text.trim()) ?? 8123;
      final server = await ref.read(restClientProvider).probeServer(manualHost, port);
      if (server != null && !results.any((s) => s.host == server.host)) {
        results.add(server);
      }
    }

    setState(() {
      _discovered = results;
      _isScanning = false;
    });
  }

  Future<void> _connect(DiscoveredServer server) async {
    setState(() => _isConnecting = true);
    try {
      // Store server and navigate to login
      await ref.read(authManagerProvider).saveServer(
            ServerConnection(
              id: '${server.host}:${server.port}',
              name: server.name ?? 'OVYON Server',
              host: server.host,
              port: server.port,
              useTls: true,
              version: server.version,
            ),
          );
      if (mounted) context.go('/login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isConnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration du serveur'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Découvrir un serveur',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Votre serveur OVYON / Home Assistant devrait être automatiquement détecté.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _hostController,
            decoration: InputDecoration(
              labelText: 'Adresse du serveur',
              hintText: 'homeassistant.local',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.dns_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _portController,
            decoration: InputDecoration(
              labelText: 'Port',
              hintText: '8123',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.numbers),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isScanning ? null : _discover,
            icon: _isScanning
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(_isScanning ? 'Recherche...' : 'Rechercher'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 24),
          if (_discovered.isNotEmpty)
            ..._discovered.map((server) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.dns,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    title: Text(server.name ?? 'OVYON Server'),
                    subtitle: Text('${server.host}:${server.port}'),
                    trailing: _isConnecting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : FilledButton.tonal(
                            onPressed: () => _connect(server),
                            child: const Text('Connect'),
                          ),
                  ),
                )),
          if (_discovered.isEmpty && !_isScanning)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.wifi_off, size: 48, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('Aucun serveur trouvé'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
