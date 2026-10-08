import 'chat_message.dart';

class ChatMessagesPage {
  const ChatMessagesPage({required this.items, required this.hasMore});

  factory ChatMessagesPage.fromJson(Map<String, dynamic> json) => ChatMessagesPage(
    items: (json['items'] as List<dynamic>)
        .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
    hasMore: json['hasMore'] as bool? ?? false,
  );

  final List<ChatMessage> items;
  final bool hasMore;
}
