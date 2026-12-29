import 'dart:async';

import '../audio/call_audio.dart';
import '../audio/call_audio_state.dart';
import '../models/call_join_key.dart';

class FakeCallAudio implements CallAudio {
  final _states = StreamController<CallAudioState>.broadcast(sync: true);
  final List<String> joined = [];
  final List<String> waiting = [];
  bool open = false;
  bool muted = false;
  bool speaker = false;
  int failures = 0;
  int preparations = 0;

  void emit(CallAudioState state) => _states.add(state);

  @override
  Stream<CallAudioState> get states => _states.stream;

  @override
  Future<void> prepare() async => preparations++;

  @override
  Future<bool> connect(CallJoinKey key) async {
    waiting.add(key.token);
    return true;
  }

  @override
  Future<void> join(CallJoinKey key, {required bool muted, required bool speaker}) async {
    if (failures > 0) {
      failures--;
      throw Exception('no audio');
    }
    joined.add(key.token);
    open = true;
    this.muted = muted;
    this.speaker = speaker;
  }

  @override
  Future<void> setMuted(bool muted) async => this.muted = muted;

  @override
  Future<void> setSpeaker(bool speaker) async => this.speaker = speaker;

  @override
  Future<void> leave() async => open = false;
}
