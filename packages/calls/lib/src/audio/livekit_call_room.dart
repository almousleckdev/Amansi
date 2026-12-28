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
      ..on<RoomDisconnectedEvent>((_) => _tell(CallAudioState.lost));
  }

  final Room _room = Room();
  final _states = StreamController<CallAudioState>.broadcast();
  LocalAudioTrack? _microphone;
  bool _closed = false;

  @override
  Stream<CallAudioState> get states => _states.stream;

  @override
  Future<void> open(CallJoinKey key) => _room.connect(key.url, key.token);

  @override
  Future<void> setMicrophone(bool open) async {
    final person = _room.localParticipant;
    if (_closed || person == null) return;
    if (person.getTrackPublicationBySource(TrackSource.microphone) != null) {
      await person.setMicrophoneEnabled(open);
      return;
    }
    if (!open) return;
    final microphone = await LocalAudioTrack.create();
    _microphone = microphone;
    if (_closed) {
      await microphone.stop();
      return;
    }
    await person.publishAudioTrack(microphone);
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _microphone?.stop();
    await _room.disconnect();
    await _room.dispose();
    await _states.close();
  }

  void _tell(CallAudioState state) {
    if (!_closed) _states.add(state);
  }
}
