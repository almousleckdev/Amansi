import '../../amansi_chat.dart';

class FakeChatVoiceRecorder implements ChatVoiceRecorder {
  bool allowed = true;
  int starts = 0;
  int stops = 0;
  int cancels = 0;

  @override
  Future<bool> start() async {
    if (allowed) starts++;
    return allowed;
  }

  @override
  Future<String?> stop() async {
    stops++;
    return '/tmp/voice.m4a';
  }

  @override
  Future<void> cancel() async {
    cancels++;
  }

  @override
  Future<void> dispose() async {}
}
