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
  Future<bool>? _ahead;
  bool _muted = false;
  bool _open = false;
  bool _applying = false;

  @override
  Stream<CallAudioState> get states => _states.stream;

  @override
  Future<void> prepare() => sound.prepare();

  @override
  Future<bool> connect(CallJoinKey key) async {
    if (_room != null) return false;
    return _ahead = _opens(_enter(), key);
  }

  Future<bool> _opens(CallRoom room, CallJoinKey key) async {
    try {
      await room.open(key);
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> join(CallJoinKey key, {required bool muted, required bool speaker}) async {
    _muted = muted;
    if (await _joinTheWaitingRoom(speaker)) return;
    final previous = _detach();
    final room = _enter();
    try {
      await previous?.close();
      await sound.prepare();
      await sound.setSpeaker(speaker);
      if (!identical(_room, room)) return;
      await Future.wait([room.open(key), if (!_muted) room.warmMicrophone()]);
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

  Future<bool> _joinTheWaitingRoom(bool speaker) async {
    final room = _room;
    final opening = _ahead;
    if (room == null || opening == null) return false;
    final opened = await opening;
    if (!identical(_room, room)) return true;
    if (!opened) return false;
    try {
      await sound.setSpeaker(speaker);
      if (!identical(_room, room)) return true;
      _ahead = null;
      _open = true;
      await _applyMicrophone(room);
      if (identical(_room, room)) _states.add(CallAudioState.joined);
      return true;
    } on Object {
      return !identical(_room, room);
    }
  }

  CallRoom _enter() {
    final room = createRoom();
    _room = room;
    _roomStates = room.states.listen((state) {
      if (state == CallAudioState.lost) _ahead = null;
      _states.add(state);
    });
    return room;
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
    _ahead = null;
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
