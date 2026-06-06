import 'entity.dart';

class StateChangedEvent {
  final String entityId;
  final String? oldState;
  final String newState;
  final Map<String, dynamic>? oldAttributes;
  final Map<String, dynamic>? newAttributes;

  StateChangedEvent({
    required this.entityId,
    this.oldState,
    required this.newState,
    this.oldAttributes,
    this.newAttributes,
  });

  factory StateChangedEvent.fromJson(Map<String, dynamic> json) {
    final eventData = json['event']?['data'] as Map<String, dynamic>?;
    final oldData = eventData?['old_state'] as Map<String, dynamic>?;
    final newData = eventData?['new_state'] as Map<String, dynamic>?;

    return StateChangedEvent(
      entityId: newData?['entity_id'] as String? ?? oldData?['entity_id'] as String? ?? '',
      oldState: oldData?['state']?.toString(),
      newState: newData?['state']?.toString() ?? 'unknown',
      oldAttributes: oldData?['attributes'] as Map<String, dynamic>?,
      newAttributes: newData?['attributes'] as Map<String, dynamic>?,
    );
  }

  bool get isAvailabilityChange => oldState == 'unavailable' || newState == 'unavailable';
}
