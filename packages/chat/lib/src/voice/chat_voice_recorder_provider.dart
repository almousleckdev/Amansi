import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_voice_recorder.dart';
import 'device_chat_voice_recorder.dart';

final chatVoiceRecorderProvider = Provider.autoDispose<ChatVoiceRecorder>((ref) {
  final recorder = DeviceChatVoiceRecorder();
  ref.onDispose(() => unawaited(recorder.dispose()));
  return recorder;
});
