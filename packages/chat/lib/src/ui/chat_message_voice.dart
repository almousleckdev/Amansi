import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_message.dart';
import '../strings/chat_strings.dart';
import '../voice/chat_playback_controller.dart';
import '../voice/chat_playback_state.dart';
import 'chat_time_format.dart';
import 'chat_voice_progress.dart';

class ChatMessageVoice extends ConsumerWidget {
  const ChatMessageVoice({super.key, required this.message});

  static const playKey = Key('chat_voice_play');
  static const _width = 200.0;

  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ChatStrings.of(context);
    final length = message.voice?.duration ?? Duration.zero;
    final playback = ref.watch(
      chatPlaybackProvider.select((state) => state.messageKey == message.clientMessageId ? state : null),
    );
    final state = playback ?? const ChatPlaybackState();
    final color = message.mine ? Colors.white : AmansiColors.primary;
    final muted = message.mine ? Colors.white70 : AmansiColors.textMuted;
    final started = playback != null && !state.failed;
    return SizedBox(
      width: _width,
      child: Row(
        children: [
          AmansiIconButton(
            key: playKey,
            icon: state.playing ? AmansiIcons.pause : AmansiIcons.play,
            tooltip: state.playing ? strings.pauseVoice : strings.playVoice,
            color: color,
            size: 28,
            onPressed: message.voice == null ? null : () => ref.read(chatPlaybackProvider.notifier).toggle(message),
          ),
          const SizedBox(width: AmansiSpacing.xs),
          Expanded(
            child: state.failed
                ? Text(strings.voiceUnavailable, style: TextStyle(color: muted, fontSize: 12))
                : ChatVoiceProgress(position: state.position, length: length, color: color),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(
            ChatTimeFormat.length(started ? state.position : length),
            style: TextStyle(color: muted, fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
