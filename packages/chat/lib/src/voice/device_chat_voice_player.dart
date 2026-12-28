import 'package:audioplayers/audioplayers.dart';

import '../models/chat_voice_note.dart';
import 'chat_voice_player.dart';

class DeviceChatVoicePlayer implements ChatVoicePlayer {
  static const _mimeType = 'audio/mp4';

  final AudioPlayer _player = AudioPlayer();

  @override
  Stream<Duration> get positions => _player.onPositionChanged;

  @override
  Stream<void> get completions => _player.onPlayerComplete;

  @override
  Future<void> play(ChatVoiceNote note) {
    final path = note.localPath;
    return _player.play(
      path == null ? UrlSource(note.url!, mimeType: _mimeType) : DeviceFileSource(path, mimeType: _mimeType),
      ctx: AudioContext(
        iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
        android: const AudioContextAndroid(
          contentType: AndroidContentType.speech,
          audioFocus: AndroidAudioFocus.gainTransient,
        ),
      ),
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
