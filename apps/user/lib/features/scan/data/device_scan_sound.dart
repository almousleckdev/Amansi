import 'package:audioplayers/audioplayers.dart';

import 'scan_sound.dart';

class DeviceScanSound implements ScanSound {
  static const _asset = 'assets/sounds/scan_tink.wav';

  AudioPlayer? _player;

  @override
  Future<void> play() {
    final player = _player ??= AudioPlayer()..audioCache = AudioCache(prefix: '');
    return player.play(
      AssetSource(_asset),
      mode: PlayerMode.lowLatency,
      ctx: AudioContext(
        iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
  }

  @override
  Future<void> dispose() async => _player?.dispose();
}
