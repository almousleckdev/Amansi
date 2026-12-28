import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_voice_note.dart';
import '../strings/chat_strings.dart';
import '../voice/chat_recording_controller.dart';
import 'chat_time_format.dart';

class ChatRecordingBar extends ConsumerStatefulWidget {
  const ChatRecordingBar({super.key, required this.elapsed, required this.onRecorded});

  static const deleteKey = Key('chat_recording_delete');
  static const sendKey = Key('chat_recording_send');

  final Duration elapsed;
  final void Function(ChatVoiceNote recording) onRecorded;

  @override
  ConsumerState<ChatRecordingBar> createState() => _ChatRecordingBarState();
}

class _ChatRecordingBarState extends ConsumerState<ChatRecordingBar> {
  late final AppLifecycleListener _lifecycle;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: () => ref.read(chatRecordingProvider.notifier).hold());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    _sending = true;
    final tooShort = ChatStrings.of(context).voiceTooShort;
    final onRecorded = widget.onRecorded;
    final screen = Navigator.of(context).context;
    final recording = await ref.read(chatRecordingProvider.notifier).finish();
    if (recording != null) {
      onRecorded(recording);
    } else if (screen.mounted) {
      showAmansiMessage(screen, tooShort, tone: AmansiMessageTone.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    return Row(
      children: [
        AmansiIconButton(
          key: ChatRecordingBar.deleteKey,
          icon: AmansiIcons.delete,
          tooltip: strings.deleteRecording,
          color: AmansiColors.danger,
          onPressed: ref.read(chatRecordingProvider.notifier).cancel,
        ),
        const SizedBox(width: AmansiSpacing.s),
        const DecoratedBox(
          decoration: BoxDecoration(color: AmansiColors.danger, shape: BoxShape.circle),
          child: SizedBox.square(dimension: 8),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Text(
          ChatTimeFormat.length(widget.elapsed),
          style: const TextStyle(fontSize: 14, fontFeatures: [FontFeature.tabularFigures()]),
        ),
        const Spacer(),
        AmansiIconButton(
          key: ChatRecordingBar.sendKey,
          icon: AmansiIcons.send,
          tooltip: strings.sendTooltip,
          color: AmansiColors.primary,
          onPressed: _send,
        ),
      ],
    );
  }
}
