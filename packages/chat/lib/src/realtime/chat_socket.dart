import '../models/chat_event.dart';

abstract class ChatSocket {
  Stream<ChatEvent> get events;

  Stream<bool> get connection;

  bool get isConnected;

  Future<void> start();

  Future<void> stop();

  void typing(String conversationId);
}
