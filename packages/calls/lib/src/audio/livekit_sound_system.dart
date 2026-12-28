import 'dart:async';

import 'package:livekit_client/livekit_client.dart';

import '../phone/apple_call_bridge.dart';
import 'call_sound_system.dart';

class LiveKitSoundSystem implements CallSoundSystem {
  LiveKitSoundSystem({this.apple}) {
    _appleAudio = apple?.audioActive.listen((active) {
      if (_ready) unawaited(_followApple(active));
    });
  }

  final AppleCallBridge? apple;
  StreamSubscription<bool>? _appleAudio;
  bool _ready = false;

  @override
  Future<void> prepare() async {
    await LiveKitClient.initialize();
    final bridge = apple;
    if (bridge == null) return;
    await AudioManager.instance.setAudioSessionManagementMode(AudioSessionManagementMode.externalCallSystem);
    _ready = true;
    await _followApple(bridge.isAudioActive);
  }

  @override
  Future<void> setSpeaker(bool speaker) => AudioManager.instance.setSpeakerOutputPreferred(speaker);

  @override
  Future<void> dispose() async => unawaited(_appleAudio?.cancel());

  Future<void> _followApple(bool active) => AudioManager.instance.setEngineAvailability(
    active ? AudioEngineAvailability.defaultAvailability : AudioEngineAvailability.none,
  );
}
