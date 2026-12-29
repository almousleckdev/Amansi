import '../models/call_join_key.dart';
import 'call_audio_state.dart';

abstract interface class CallRoom {
  Stream<CallAudioState> get states;

  Future<void> open(CallJoinKey key);

  Future<void> warmMicrophone();

  Future<void> setMicrophone(bool open);

  Future<void> close();
}
