abstract interface class TopicConnection {
  Stream<String> get frames;

  Stream<bool> get connection;

  bool get isConnected;

  Future<void> start();

  Future<void> stop();

  void send(String destination);
}
