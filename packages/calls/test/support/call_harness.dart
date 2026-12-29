import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:amansi_realtime/testing.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CallHarness {
  final FakeCallApi api = FakeCallApi();
  final FakeCallAudio audio = FakeCallAudio();
  final FakeCallTone tone = FakeCallTone();
  final FakeCallPhone phone = FakeCallPhone();
  final FakeMicrophoneAccess microphone = FakeMicrophoneAccess();
  final FakeTopicConnection connection = FakeTopicConnection();
  final FakeCallTokenSource tokens = FakeCallTokenSource();
  DateTime Function() now = () => callNow;

  List<Override> get overrides => [
    ...callTestOverrides(
      api: api,
      audio: audio,
      tone: tone,
      phone: phone,
      microphone: microphone,
      tokens: tokens,
      connection: connection,
    ),
    callClockProvider.overrideWithValue(() => now()),
  ];

  void run(void Function(FakeAsync time, ProviderContainer container, CallController calls) body) {
    fakeAsync((time) {
      now = () => callNow.add(time.elapsed);
      final container = ProviderContainer(overrides: overrides);
      final calls = container.read(callProvider.notifier);
      body(time, container, calls);
      container.dispose();
      time.flushTimers();
    });
  }
}
