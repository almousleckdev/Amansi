import 'dart:async';

import '../topic_connection.dart';

class FakeTopicConnection implements TopicConnection {
  final _frames = StreamController<String>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  bool _connected = false;
  int starts = 0;
  int stops = 0;
  final List<String> sent = [];

  @override
  Stream<String> get frames => _frames.stream;

  @override
  Stream<bool> get connection => _connection.stream;

  @override
  bool get isConnected => _connected;

  @override
  Future<void> start() async => starts++;

  @override
  Future<void> stop() async {
    stops++;
    setConnected(false);
  }

  @override
  void send(String destination) => sent.add(destination);

  void setConnected(bool connected) {
    if (_connected == connected) return;
    _connected = connected;
    _connection.add(connected);
  }

  void receive(String frame) => _frames.add(frame);
}
