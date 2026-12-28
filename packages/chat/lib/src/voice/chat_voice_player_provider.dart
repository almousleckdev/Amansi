import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_voice_player.dart';
import 'device_chat_voice_player.dart';

final chatVoicePlayerProvider = Provider.autoDispose<ChatVoicePlayer>((ref) {
  final player = DeviceChatVoicePlayer();
  ref.onDispose(() => unawaited(player.dispose()));
  return player;
});
