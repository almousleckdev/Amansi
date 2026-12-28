import 'package:amansi_calls/amansi_calls.dart';

class FakeCallSoundSystem implements CallSoundSystem {
  final List<String> actions = [];

  @override
  Future<void> prepare() async => actions.add('prepare');

  @override
  Future<void> setSpeaker(bool speaker) async => actions.add('speaker:$speaker');

  @override
  Future<void> dispose() async => actions.add('dispose');
}
