import '../phone/apple_call_bridge.dart';
import 'call_tone.dart';

class AppleCallTone implements CallTone {
  AppleCallTone(this._bridge);

  final AppleCallBridge _bridge;

  @override
  Future<void> play({required bool speaker}) => _bridge.playRingback(speaker: speaker);

  @override
  Future<void> stop() => _bridge.stopRingback();
}
