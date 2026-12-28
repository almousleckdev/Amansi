abstract class ChatVoiceRecorder {
  Future<bool> start();

  Future<String?> stop();

  Future<void> cancel();

  Future<void> dispose();
}
