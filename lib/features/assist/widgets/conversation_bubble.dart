import 'package:flutter/material.dart';
import 'package:ovyon_mobile/api/models/assist.dart';

class ConversationBubble extends StatelessWidget {
  final ConversationMessage message;

  const ConversationBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.role == 'user';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ..._avatar(theme),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color: isUser
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (isUser) ..._avatar(theme),
        ],
      ),
    );
  }

  List<Widget> _avatar(ThemeData theme) {
    return [
      const SizedBox(width: 8),
      CircleAvatar(
        radius: 12,
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Icon(
          message.role == 'user' ? Icons.person : Icons.smart_toy,
          size: 14,
        ),
      ),
    ];
  }
}
