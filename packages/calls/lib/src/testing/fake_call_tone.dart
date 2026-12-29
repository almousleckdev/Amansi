import '../tone/call_tone.dart';

class FakeCallTone implements CallTone {
  bool playing = false;
  bool speaker = false;
  int plays = 0;

  @override
  Future<void> play({required bool speaker}) async {
    if (!playing) plays++;
    playing = true;
    this.speaker = speaker;
  }

  @override
  Future<void> stop() async => playing = false;
}
