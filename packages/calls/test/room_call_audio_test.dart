import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_call_room.dart';
import 'support/fake_call_sound_system.dart';

void main() {
  const key = CallJoinKey(url: 'wss://calls.test', token: 'join');
  late List<FakeCallRoom> rooms;
  late FakeCallSoundSystem sound;
  late RoomCallAudio audio;
  Completer<void>? openGate;

  setUp(() {
    rooms = [];
    openGate = null;
    sound = FakeCallSoundSystem();
    audio = RoomCallAudio(
      sound: sound,
      createRoom: () {
        final room = FakeCallRoom(openGate: openGate);
        rooms.add(room);
        return room;
      },
    );
  });

  test('the sound system is ready before the room opens', () async {
    final states = <CallAudioState>[];
    audio.states.listen(states.add);
    await audio.join(key, muted: false, speaker: false);
    expect(sound.actions, ['prepare', 'speaker:false']);
    expect(rooms.single.microphone, isTrue);
    await pumpEventQueue();
    expect(states, [CallAudioState.joined]);
  });

  test('muting while the room opens keeps the microphone closed', () async {
    final gate = openGate = Completer<void>();
    final join = audio.join(key, muted: false, speaker: false);
    await pumpEventQueue();
    await audio.setMuted(true);
    gate.complete();
    await join;
    expect(rooms.single.microphone, isFalse);
    expect(rooms.single.wasHeard, isFalse);
  });

  test('muting while the microphone opens closes it again', () async {
    rooms.clear();
    final gate = Completer<void>();
    final slow = FakeCallRoom(microphoneGate: gate);
    final audio = RoomCallAudio(sound: sound, createRoom: () => slow);
    final join = audio.join(key, muted: false, speaker: false);
    await pumpEventQueue();
    await audio.setMuted(true);
    gate.complete();
    await join;
    expect(slow.microphone, isFalse);
  });

  test('leaving while the room opens closes it and says nothing', () async {
    final gate = openGate = Completer<void>();
    final states = <CallAudioState>[];
    audio.states.listen(states.add);
    final join = audio.join(key, muted: false, speaker: false);
    await pumpEventQueue();
    await audio.leave();
    gate.complete();
    await join;
    await pumpEventQueue();
    expect(rooms.single.closed, isTrue);
    expect(rooms.single.wasHeard, isFalse);
    expect(states, isEmpty);
  });

  test('a room that cannot open is closed and the error is told', () async {
    final broken = FakeCallRoom(fails: true);
    final audio = RoomCallAudio(sound: sound, createRoom: () => broken);
    await expectLater(audio.join(key, muted: false, speaker: false), throwsException);
    expect(broken.closed, isTrue);
  });

  test('waiting in the room keeps the microphone closed until the call is answered', () async {
    expect(await audio.connect(key), isTrue);
    expect(rooms.single.isOpen, isTrue);
    expect(rooms.single.wasHeard, isFalse);

    await audio.join(key, muted: false, speaker: true);
    expect(rooms, hasLength(1));
    expect(rooms.single.microphone, isTrue);
    expect(sound.actions, contains('speaker:true'));
  });

  test('an answer that comes while the waiting room still opens uses that room', () async {
    final gate = openGate = Completer<void>();
    unawaited(audio.connect(key));
    final join = audio.join(key, muted: false, speaker: false);
    await pumpEventQueue();
    gate.complete();
    await join;
    expect(rooms, hasLength(1));
    expect(rooms.single.microphone, isTrue);
  });

  test('when the waiting room fails the call joins a new one', () async {
    final made = [FakeCallRoom(fails: true), FakeCallRoom()];
    var next = 0;
    final audio = RoomCallAudio(sound: sound, createRoom: () => made[next++]);
    expect(await audio.connect(key), isFalse);
    await audio.join(key, muted: false, speaker: false);
    expect(made.first.closed, isTrue);
    expect(made.last.microphone, isTrue);
  });

  test('leaving the waiting room during the answer never opens the microphone', () async {
    final gate = openGate = Completer<void>();
    unawaited(audio.connect(key));
    final join = audio.join(key, muted: false, speaker: false);
    await pumpEventQueue();
    await audio.leave();
    gate.complete();
    await join;
    expect(rooms, hasLength(1));
    expect(rooms.single.wasHeard, isFalse);
  });
}
