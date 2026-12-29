import 'package:audioplayers/audioplayers.dart';

import 'call_tone.dart';

class DeviceCallTone implements CallTone {
  static const _asset = 'packages/amansi_calls/assets/ringback.wav';

  AudioPlayer? _player;
  bool _wanted = false;

  @override
  Future<void> play({required bool speaker}) async {
    _wanted = true;
    final player = _player ??= AudioPlayer()..audioCache = AudioCache(prefix: '');
    await player.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: speaker,
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.voiceCommunication,
          audioFocus: AndroidAudioFocus.gainTransient,
        ),
      ),
    );
    if (!_wanted || player.state == PlayerState.playing) return;
    await player.setReleaseMode(ReleaseMode.loop);
    await player.play(AssetSource(_asset));
    if (!_wanted) await _release(player);
  }

  @override
  Future<void> stop() async {
    _wanted = false;
    final player = _player;
    _player = null;
    if (player != null) await _release(player);
  }

  static Future<void> _release(AudioPlayer player) async {
    await player.stop();
    await player.dispose();
  }
}
