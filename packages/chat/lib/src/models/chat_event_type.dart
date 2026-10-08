enum ChatEventType {
  message,
  delivered,
  read,
  typing,
  presence,
  conversationEnded;

  static ChatEventType? parse(String? value) => switch (value) {
    'MESSAGE' => message,
    'DELIVERED' => delivered,
    'READ' => read,
    'TYPING' => typing,
    'PRESENCE' => presence,
    'CONVERSATION_ENDED' => conversationEnded,
    _ => null,
  };
}
