import '../models/chat_voice_note.dart';

abstract class ChatVoicePlayer {
  Stream<Duration> get positions;

  Stream<void> get completions;

  Future<void> play(ChatVoiceNote note);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<void> dispose();
}
