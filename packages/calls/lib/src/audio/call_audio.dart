import '../models/call_join_key.dart';
import 'call_audio_state.dart';

abstract interface class CallAudio {
  Stream<CallAudioState> get states;

  Future<void> prepare();

  Future<void> join(CallJoinKey key, {required bool muted, required bool speaker});

  Future<void> setMuted(bool muted);

  Future<void> setSpeaker(bool speaker);

  Future<void> leave();
}
