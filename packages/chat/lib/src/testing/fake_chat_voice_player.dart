import 'dart:async';

import '../../amansi_chat.dart';

class FakeChatVoicePlayer implements ChatVoicePlayer {
  final StreamController<Duration> positionController = StreamController<Duration>.broadcast();
  final StreamController<void> completionController = StreamController<void>.broadcast();
  final List<String> calls = [];
  Exception? failure;

  @override
  Stream<Duration> get positions => positionController.stream;

  @override
  Stream<void> get completions => completionController.stream;

  @override
  Future<void> play(ChatVoiceNote note) async {
    calls.add('play:${note.url ?? note.localPath}');
    if (failure != null) throw failure!;
  }

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> resume() async => calls.add('resume');

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<void> dispose() async {}
}
