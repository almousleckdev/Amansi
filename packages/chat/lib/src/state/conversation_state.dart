import '../models/chat_conversation.dart';
import '../models/chat_message.dart';

class ConversationState {
  const ConversationState({
    required this.conversation,
    required this.messages,
    required this.hasMoreOlder,
    this.loadingOlder = false,
    this.counterpartTyping = false,
  });

  final ChatConversation conversation;
  final List<ChatMessage> messages;
  final bool hasMoreOlder;
  final bool loadingOlder;
  final bool counterpartTyping;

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
  }) => ConversationState(
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    counterpartTyping: counterpartTyping ?? this.counterpartTyping,
  );
}
