import 'dart:async';

import '../../amansi_chat.dart';

class FakeChatSocket implements ChatSocket {
  final _events = StreamController<ChatEvent>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  final List<String> typed = [];
  bool connected = false;
  int starts = 0;
  int stops = 0;

  @override
  Stream<ChatEvent> get events => _events.stream;

  @override
  Stream<bool> get connection => _connection.stream;

  @override
  bool get isConnected => connected;

  void emit(ChatEvent event) => _events.add(event);

  void setConnected(bool value) {
    connected = value;
    _connection.add(value);
  }

  @override
  Future<void> start() async {
    starts++;
  }

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  void typing(String conversationId) {
    typed.add(conversationId);
  }
}
