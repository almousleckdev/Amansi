import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_message.dart';
import '../state/chat_audio_busy_provider.dart';
import 'chat_playback_state.dart';
import 'chat_recording_controller.dart';
import 'chat_voice_player.dart';
import 'chat_voice_player_provider.dart';

class ChatPlaybackController extends AutoDisposeNotifier<ChatPlaybackState> {
  late ChatVoicePlayer _player;

  @override
  ChatPlaybackState build() {
    _player = ref.watch(chatVoicePlayerProvider);
    ref.listen(chatAudioBusyProvider, (_, busy) {
      if (busy) unawaited(stop());
    });
    final subscriptions = <StreamSubscription<void>>[
      _player.positions.listen((position) {
        if (state.playing) state = state.copyWith(position: position);
      }),
      _player.completions.listen((_) => state = const ChatPlaybackState()),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
    });
    return const ChatPlaybackState();
  }

  Future<void> toggle(ChatMessage message) async {
    final voice = message.voice;
    if (voice == null || ref.read(chatAudioBusyProvider) || ref.read(chatRecordingProvider) != null) return;
    final key = message.clientMessageId;
    if (state.messageKey == key && !state.failed) {
      final playing = !state.playing;
      state = state.copyWith(playing: playing);
      await _attempt(key, playing ? _player.resume : _player.pause);
      return;
    }
    state = ChatPlaybackState(messageKey: key, playing: true);
    await _attempt(key, () => _player.play(voice));
  }

  Future<void> stop() async {
    if (state.messageKey == null) return;
    state = const ChatPlaybackState();
    await _player.stop();
  }

  Future<void> _attempt(String key, Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      if (state.messageKey == key) state = ChatPlaybackState(messageKey: key, failed: true);
    }
  }
}

final chatPlaybackProvider = NotifierProvider.autoDispose<ChatPlaybackController, ChatPlaybackState>(
  ChatPlaybackController.new,
);
