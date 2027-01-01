import 'dart:convert';

import 'package:amansi_realtime/amansi_realtime.dart';

import '../models/chat_event.dart';
import '../models/chat_role.dart';
import 'chat_socket.dart';

class TopicChatSocket implements ChatSocket {
  TopicChatSocket({required this.topic, required this.selfRole});

  final TopicConnection topic;
  final ChatRole selfRole;

  @override
  late final Stream<ChatEvent> events = topic.frames.expand(_eventsOf).asBroadcastStream();

  @override
  Stream<bool> get connection => topic.connection;

  @override
  bool get isConnected => topic.isConnected;

  @override
  Future<void> start() => topic.start();

  @override
  Future<void> stop() => topic.stop();

  @override
  void typing(String conversationId) => topic.send('/app/chat/conversations/$conversationId/typing');

  Iterable<ChatEvent> _eventsOf(String frame) {
    try {
      final event = ChatEvent.fromJson(jsonDecode(frame) as Map<String, dynamic>, selfRole);
      return [?event];
    } on FormatException {
      return const [];
    }
  }
}
