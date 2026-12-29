import 'dart:async';

import 'package:livekit_client/livekit_client.dart';

import '../models/call_join_key.dart';
import 'call_audio_state.dart';
import 'call_room.dart';

class LiveKitCallRoom implements CallRoom {
  LiveKitCallRoom() {
    _room.createListener()
      ..on<ReconnectingEvent>((_) => _tell(CallAudioState.reconnecting))
      ..on<RoomReconnectedEvent>((_) => _tell(CallAudioState.joined))
      ..on<ParticipantConnectedEvent>((_) => _tell(CallAudioState.joined))
      ..on<TrackSubscribedEvent>((_) => _tell(CallAudioState.heard))
      ..on<RoomDisconnectedEvent>((_) => _tell(CallAudioState.lost));
  }

  final Room _room = Room();
  final _states = StreamController<CallAudioState>.broadcast();
  Future<LocalAudioTrack>? _microphone;
  bool _closed = false;

  @override
  Stream<CallAudioState> get states => _states.stream;

  @override
  Future<void> open(CallJoinKey key) => _room.connect(key.url, key.token);

  @override
  Future<void> warmMicrophone() async {
    if (!_closed) await (_microphone ??= LocalAudioTrack.create());
  }

  @override
  Future<void> setMicrophone(bool open) async {
    final person = _room.localParticipant;
    if (_closed || person == null) return;
    if (person.getTrackPublicationBySource(TrackSource.microphone) != null) {
      await person.setMicrophoneEnabled(open);
      return;
    }
    if (!open) return;
    final microphone = await (_microphone ??= LocalAudioTrack.create());
    if (!_closed) await person.publishAudioTrack(microphone);
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _stopMicrophone();
    await _room.disconnect();
    await _room.dispose();
    await _states.close();
  }

  Future<void> _stopMicrophone() async {
    try {
      await (await _microphone)?.stop();
    } on Object {
      return;
    }
  }

  void _tell(CallAudioState state) {
    if (!_closed) _states.add(state);
  }
}
