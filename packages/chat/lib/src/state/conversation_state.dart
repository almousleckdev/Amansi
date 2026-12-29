import '../models/chat_conversation.dart';
import '../models/chat_message.dart';

class ConversationState {
  ConversationState({
    required this.conversation,
    required this.messages,
    required this.hasMoreOlder,
    this.loadingOlder = false,
    this.counterpartTyping = false,
    this.unreadCount = 0,
    this.unreadUpTo = 0,
  });

  final ChatConversation conversation;
  final List<ChatMessage> messages;
  final bool hasMoreOlder;
  final bool loadingOlder;
  final bool counterpartTyping;
  final int unreadCount;
  final int unreadUpTo;

  late final int? firstUnreadSequence = _findFirstUnread();

  bool isUnread(ChatMessage message) {
    final sequence = message.sequence;
    if (unreadCount == 0 || sequence == null || sequence > unreadUpTo || !message.needsAttention) return false;
    return sequence >= (firstUnreadSequence ?? 0);
  }

  int? _findFirstUnread() {
    var remaining = unreadCount;
    if (remaining == 0) return null;
    for (final message in messages.reversed) {
      final sequence = message.sequence;
      if (sequence == null || sequence > unreadUpTo || !message.needsAttention) continue;
      remaining--;
      if (remaining == 0) return sequence;
    }
    return null;
  }

  int? get lastConfirmedSequence {
    for (var index = messages.length - 1; index >= 0; index--) {
      final sequence = messages[index].sequence;
      if (sequence != null) return sequence;
    }
    return null;
  }

  int? get firstConfirmedSequence {
    for (final message in messages) {
      if (message.sequence != null) return message.sequence;
    }
    return null;
  }

  ConversationState copyWith({
    ChatConversation? conversation,
    List<ChatMessage>? messages,
    bool? hasMoreOlder,
    bool? loadingOlder,
    bool? counterpartTyping,
    int? unreadCount,
    int? unreadUpTo,
  }) => ConversationState(
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    counterpartTyping: counterpartTyping ?? this.counterpartTyping,
    unreadCount: unreadCount ?? this.unreadCount,
    unreadUpTo: unreadUpTo ?? this.unreadUpTo,
  );
}
