import 'dart:async';

import '../models/call_join_key.dart';
import 'call_audio.dart';
import 'call_audio_state.dart';
import 'call_room.dart';
import 'call_sound_system.dart';

class RoomCallAudio implements CallAudio {
  RoomCallAudio({required this.sound, required this.createRoom});

  final CallSoundSystem sound;
  final CallRoom Function() createRoom;
  final _states = StreamController<CallAudioState>.broadcast();
  StreamSubscription<CallAudioState>? _roomStates;
  CallRoom? _room;
  bool _muted = false;
  bool _open = false;
  bool _applying = false;

  @override
  Stream<CallAudioState> get states => _states.stream;

  @override
  Future<void> prepare() => sound.prepare();

  @override
  Future<void> join(CallJoinKey key, {required bool muted, required bool speaker}) async {
    final previous = _detach();
    _muted = muted;
    final room = createRoom();
    _room = room;
    _roomStates = room.states.listen(_states.add);
    try {
      await previous?.close();
      await sound.prepare();
      await sound.setSpeaker(speaker);
      if (!identical(_room, room)) return;
      await room.open(key);
      if (!identical(_room, room)) return await room.close();
      _open = true;
      await _applyMicrophone(room);
      if (identical(_room, room)) _states.add(CallAudioState.joined);
    } on Object {
      if (!identical(_room, room)) return;
      await leave();
      rethrow;
    }
  }

  @override
  Future<void> setMuted(bool muted) async {
    _muted = muted;
    final room = _room;
    if (room != null && _open && !_applying) await _applyMicrophone(room);
  }

  @override
  Future<void> setSpeaker(bool speaker) => sound.setSpeaker(speaker);

  @override
  Future<void> leave() async => _detach()?.close();

  CallRoom? _detach() {
    final room = _room;
    _room = null;
    _open = false;
    _applying = false;
    unawaited(_roomStates?.cancel());
    _roomStates = null;
    return room;
  }

  Future<void> dispose() async {
    await leave();
    await sound.dispose();
  }

  Future<void> _applyMicrophone(CallRoom room) async {
    _applying = true;
    try {
      bool applied;
      do {
        applied = _muted;
        await room.setMicrophone(!applied);
      } while (identical(_room, room) && applied != _muted);
    } finally {
      if (identical(_room, room)) _applying = false;
    }
  }
}
