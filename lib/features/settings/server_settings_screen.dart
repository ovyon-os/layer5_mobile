import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ovyon_mobile/api/models/server.dart';
import 'package:ovyon_mobile/core/di/providers.dart';

class ServerSettingsScreen extends ConsumerStatefulWidget {
  const ServerSettingsScreen({super.key});

  @override
  ConsumerState<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends ConsumerState<ServerSettingsScreen> {
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  final _tokenController = TextEditingController();
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final server = ref.read(authManagerProvider).server;
    if (server != null) {
      _hostController.text = server.host;
      _portController.text = server.port.toString();
      _tokenController.text = server.accessToken ?? '';
    }
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() => _isTesting = true);
    try {
      final auth = ref.read(authManagerProvider);
      final testServer = ServerConnection(
        id: '${_hostController.text}:${_portController.text}',
        name: 'OVYON Server',
        host: _hostController.text,
        port: int.tryParse(_portController.text) ?? 8123,
        useTls: true,
        accessToken: _tokenController.text.isNotEmpty ? _tokenController.text : null,
      );
      await auth.saveServer(testServer);
      final valid = await ref.read(restClientProvider).validateToken();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(valid ? '✅ Connexion réussie' : '⚠️ Connexion établie mais token invalide'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Échec: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _save() async {
    final auth = ref.read(authManagerProvider);
    await auth.saveServer(ServerConnection(
      id: '${_hostController.text}:${_portController.text}',
      name: 'OVYON Server',
      host: _hostController.text,
      port: int.tryParse(_portController.text) ?? 8123,
      useTls: true,
      accessToken: _tokenController.text.isNotEmpty ? _tokenController.text : null,
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paramètres sauvegardés')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Serveur')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
          const SizedBox(height: 12),
          TextField(
            controller: _tokenController,
            decoration: InputDecoration(
              labelText: 'Token d\'accès',
              hintText: 'eyJhbGciOi...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.vpn_key_outlined),
            ),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isTesting ? null : _testConnection,
                  icon: _isTesting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_find),
                  label: const Text('Tester'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Sauvegarder'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Card(
            color: theme.colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(Icons.logout, color: theme.colorScheme.onErrorContainer),
              title: Text('Déconnexion', style: TextStyle(color: theme.colorScheme.onErrorContainer)),
              onTap: () async {
                await ref.read(authManagerProvider).logout();
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Déconnecté')),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
