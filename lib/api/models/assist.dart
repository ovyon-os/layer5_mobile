class AssistResponse {
  final bool success;
  final String? response;
  final String? intent;
  final Map<String, dynamic>? intentData;
  final String? speech;
  final String? conversationId;

  AssistResponse({
    required this.success,
    this.response,
    this.intent,
    this.intentData,
    this.speech,
    this.conversationId,
  });

  factory AssistResponse.fromJson(Map<String, dynamic> json) {
    return AssistResponse(
      success: json['success'] as bool? ?? false,
      response: json['response'] as String?,
      intent: json['intent'] as String?,
      intentData: json['intent_data'] as Map<String, dynamic>?,
      speech: json['speech'] as String?,
      conversationId: json['conversation_id'] as String?,
    );
  }
}

class ConversationMessage {
  final String role;
  final String content;
  final DateTime timestamp;
  final String? agent;

  ConversationMessage({
    required this.role,
    required this.content,
    DateTime? timestamp,
    this.agent,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'agent': agent,
      };

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}
