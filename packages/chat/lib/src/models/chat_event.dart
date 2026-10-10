import 'chat_event_type.dart';
import 'chat_message.dart';
import 'chat_role.dart';

class ChatEvent {
  const ChatEvent({required this.type, this.conversationId, this.message, this.role, this.sequence, this.online});

  static ChatEvent? fromJson(Map<String, dynamic> json, ChatRole selfRole) {
    final type = ChatEventType.parse(json['type'] as String?);
    if (type == null) return null;
    final message = json['message'] as Map<String, dynamic>?;
    final role = json['role'] as String?;
    return ChatEvent(
      type: type,
      conversationId: json['conversationId'] as String?,
      message: message == null ? null : ChatMessage.fromJson(message, selfRole: selfRole),
      role: role == null ? null : ChatRole.parse(role),
      sequence: (json['sequence'] as num?)?.toInt(),
      online: json['online'] as bool?,
    );
  }

  final ChatEventType type;
  final String? conversationId;
  final ChatMessage? message;
  final ChatRole? role;
  final int? sequence;
  final bool? online;
}
