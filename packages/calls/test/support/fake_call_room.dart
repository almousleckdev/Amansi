import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';

class FakeCallRoom implements CallRoom {
  FakeCallRoom({this.fails = false, this.microphoneGate, this.openGate});

  final bool fails;
  final Completer<void>? microphoneGate;
  final Completer<void>? openGate;
  bool isOpen = false;
  bool microphone = false;
  bool wasHeard = false;
  bool closed = false;

  @override
  Stream<CallAudioState> get states => const Stream.empty();

  @override
  Future<void> open(CallJoinKey key) async {
    await openGate?.future;
    if (fails) throw Exception('no room');
    isOpen = true;
  }

  @override
  Future<void> warmMicrophone() async {}

  @override
  Future<void> setMicrophone(bool open) async {
    if (open) wasHeard = true;
    if (open) await microphoneGate?.future;
    microphone = open;
  }

  @override
  Future<void> close() async {
    closed = true;
    microphone = false;
  }
}
