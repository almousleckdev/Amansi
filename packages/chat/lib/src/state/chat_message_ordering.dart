import '../models/chat_message.dart';
import '../models/chat_message_status.dart';

List<ChatMessage> mergeChatMessages(List<ChatMessage> current, Iterable<ChatMessage> incoming) {
  final byClientId = <String, ChatMessage>{for (final message in current) message.clientMessageId: message};
  for (final message in incoming) {
    final existing = byClientId[message.clientMessageId];
    byClientId[message.clientMessageId] = existing == null || !existing.isConfirmed
        ? message
        : message.copyWith(status: _furthest(existing, message));
  }
  final confirmed = byClientId.values.where((message) => message.isConfirmed).toList()
    ..sort((a, b) => a.sequence!.compareTo(b.sequence!));
  final pending = byClientId.values.where((message) => !message.isConfirmed).toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return [...confirmed, ...pending];
}

ChatMessageStatus _furthest(ChatMessage existing, ChatMessage incoming) =>
    existing.status.index >= incoming.status.index ? existing.status : incoming.status;
