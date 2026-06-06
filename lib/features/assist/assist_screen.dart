import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ovyon_mobile/api/models/assist.dart';
import 'package:ovyon_mobile/api/client/rest_client.dart';
import 'package:ovyon_mobile/core/di/providers.dart';
import 'package:ovyon_mobile/features/assist/widgets/conversation_bubble.dart';
import 'package:ovyon_mobile/features/assist/widgets/voice_input.dart';

final conversationProvider =
    StateNotifierProvider<ConversationNotifier, List<ConversationMessage>>((ref) {
  return ConversationNotifier();
});

class ConversationNotifier extends StateNotifier<List<ConversationMessage>> {
  ConversationNotifier() : super([]);

  void addMessage(ConversationMessage msg) {
    state = [...state, msg];
  }

  void clear() => state = [];
}

class AssistScreen extends ConsumerStatefulWidget {
  const AssistScreen({super.key});

  @override
  ConsumerState<AssistScreen> createState() => _AssistScreenState();
}

class _AssistScreenState extends ConsumerState<AssistScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isProcessing) return;

    setState(() => _isProcessing = true);
    _textController.clear();

    ref.read(conversationProvider.notifier).addMessage(
          ConversationMessage(role: 'user', content: text),
        );

    try {
      final response = await ref.read(restClientProvider).runAssist(text: text);
      ref.read(conversationProvider.notifier).addMessage(
            ConversationMessage(
              role: 'assistant',
              content: response.response,
            ),
          );
    } catch (e) {
      ref.read(conversationProvider.notifier).addMessage(
            ConversationMessage(
              role: 'assistant',
              content: 'Désolé, je n\'ai pas pu traiter votre demande. ($e)',
            ),
          );
    }

    setState(() => _isProcessing = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messages = ref.watch(conversationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.smart_toy, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aion', style: TextStyle(fontSize: 16)),
                Text('Assistant vocal', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          if (messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => ref.read(conversationProvider.notifier).clear(),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState(theme)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    itemBuilder: (_, i) => ConversationBubble(message: messages[i]),
                  ),
          ),
          if (_isProcessing)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
            ),
            padding: EdgeInsets.only(
              left: 12,
              right: 8,
              bottom: MediaQuery.of(context).padding.bottom + 8,
              top: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Parle à Aion...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                VoiceInputButton(
                  onTextSubmitted: _sendMessage,
                  controller: _textController,
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.smart_toy, size: 64, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            'Demande à Aion',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"Allume les lumières"\n"Quel temps fait-il?"\n"Rappelle-moi de... "',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
