import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_voice_note.dart';
import '../state/chat_audio_busy_provider.dart';
import '../state/chat_clock_provider.dart';
import 'chat_playback_controller.dart';
import 'chat_recording_start.dart';
import 'chat_voice_recorder.dart';
import 'chat_voice_recorder_provider.dart';

class ChatRecordingController extends AutoDisposeNotifier<Duration?> {
  static const shortest = Duration(seconds: 1);
  static const longest = Duration(minutes: 2);
  static const _tick = Duration(milliseconds: 200);

  late ChatVoiceRecorder _recorder;
  late DateTime _startedAt;
  Timer? _timer;
  Future<String?>? _held;
  bool _starting = false;

  @override
  Duration? build() {
    _recorder = ref.watch(chatVoiceRecorderProvider);
    ref.listen(chatAudioBusyProvider, (_, busy) {
      if (busy) unawaited(cancel());
    });
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  Future<ChatRecordingStart> start() async {
    if (state != null || _starting) return ChatRecordingStart.started;
    if (ref.read(chatAudioBusyProvider)) return ChatRecordingStart.failed;
    _starting = true;
    try {
      await ref.read(chatPlaybackProvider.notifier).stop();
      if (!await _recorder.start()) return ChatRecordingStart.refused;
    } on PlatformException {
      return ChatRecordingStart.failed;
    } finally {
      _starting = false;
    }
    _held = null;
    _startedAt = ref.read(chatClockProvider)();
    state = Duration.zero;
    _timer = Timer.periodic(_tick, (_) => _measure());
    return ChatRecordingStart.started;
  }

  void hold() {
    if (state == null || _held != null) return;
    _measure();
    _hold();
  }

  Future<ChatVoiceNote?> finish() async {
    if (state == null) return null;
    hold();
    final duration = state!;
    final path = await _held;
    if (state == null) return null;
    state = null;
    if (path == null || duration < shortest) {
      await _recorder.cancel();
      return null;
    }
    return ChatVoiceNote.recorded(path: path, duration: duration);
  }

  Future<void> cancel() async {
    if (state == null) return;
    _timer?.cancel();
    state = null;
    await _held;
    await _recorder.cancel();
  }

  void _measure() {
    final elapsed = ref.read(chatClockProvider)().difference(_startedAt);
    state = elapsed < longest ? elapsed : longest;
    if (elapsed >= longest && _held == null) _hold();
  }

  void _hold() {
    _timer?.cancel();
    _held = _recorder.stop();
  }
}

final chatRecordingProvider = NotifierProvider.autoDispose<ChatRecordingController, Duration?>(
  ChatRecordingController.new,
);
