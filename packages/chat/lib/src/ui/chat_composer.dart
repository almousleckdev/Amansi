import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_voice_note.dart';
import '../state/chat_image_picker_provider.dart';
import '../state/chat_image_source.dart';
import '../strings/chat_strings.dart';
import '../voice/chat_recording_controller.dart';
import '../voice/chat_recording_start.dart';
import 'chat_recording_bar.dart';

class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    required this.onImage,
    required this.onVoice,
    required this.onTyping,
    this.quickReplies = const [],
  });

  static const inputKey = Key('chat_composer_input');
  static const sendKey = Key('chat_composer_send');
  static const recordKey = Key('chat_composer_record');
  static const attachKey = Key('chat_composer_attach');

  final void Function(String text) onSend;
  final void Function(String path) onImage;
  final void Function(ChatVoiceNote recording) onVoice;
  final VoidCallback onTyping;
  final List<String> quickReplies;

  @override
  ConsumerState<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<ChatComposer> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String value) {
    final hasText = value.trim().isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
    if (hasText) widget.onTyping();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    setState(() => _hasText = false);
  }

  void _prepare(String reply) {
    _controller.value = TextEditingValue(
      text: reply,
      selection: TextSelection.collapsed(offset: reply.length),
    );
    _changed(reply);
  }

  Future<void> _attach() async {
    final strings = ChatStrings.of(context);
    final source = await showAmansiChoiceSheet<ChatImageSource>(
      context: context,
      title: strings.attachTooltip,
      cancelLabel: strings.cancel,
      choices: [
        AmansiChoice(value: ChatImageSource.camera, label: strings.takePhoto),
        AmansiChoice(value: ChatImageSource.gallery, label: strings.choosePhoto),
      ],
    );
    if (source == null) return;
    final path = await ref.read(chatImagePickerProvider).pick(source);
    if (path != null) widget.onImage(path);
  }

  Future<void> _record() async {
    final strings = ChatStrings.of(context);
    final result = await ref.read(chatRecordingProvider.notifier).start();
    if (!mounted) return;
    switch (result) {
      case ChatRecordingStart.started:
        FocusScope.of(context).unfocus();
      case ChatRecordingStart.refused:
        showAmansiMessage(context, strings.microphoneRefused, tone: AmansiMessageTone.warning);
      case ChatRecordingStart.failed:
        showAmansiMessage(context, strings.recordingFailed, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = ref.watch(chatRecordingProvider);
    return SafeArea(
      top: false,
      child: TextFieldTapRegion(
        child: Container(
          padding: const EdgeInsets.fromLTRB(AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.s),
          decoration: const BoxDecoration(
            color: AmansiColors.surface,
            border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
          ),
          child: elapsed == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.quickReplies.isNotEmpty && !_hasText) _replies(),
                    _writing(ChatStrings.of(context)),
                  ],
                )
              : ChatRecordingBar(elapsed: elapsed, onRecorded: widget.onVoice),
        ),
      ),
    );
  }

  Widget _replies() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
    child: Row(
      spacing: AmansiSpacing.s,
      children: [
        for (final reply in widget.quickReplies)
          AmansiFilterChip(
            label: reply,
            selected: false,
            backgroundColor: AmansiColors.surfaceMuted,
            onTap: () => _prepare(reply),
          ),
      ],
    ),
  );

  Widget _writing(ChatStrings strings) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AmansiIconButton(
          key: ChatComposer.attachKey,
          icon: AmansiIcons.attach,
          tooltip: strings.attachTooltip,
          color: AmansiColors.textMuted,
          onPressed: _attach,
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
            decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
            child: AmansiInput(
              key: ChatComposer.inputKey,
              hintText: strings.writeMessage,
              controller: _controller,
              style: AmansiInputStyle.plain,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              onChanged: _changed,
            ),
          ),
        ),
        if (_hasText)
          AmansiIconButton(
            key: ChatComposer.sendKey,
            icon: AmansiIcons.send,
            tooltip: strings.sendTooltip,
            color: AmansiColors.primary,
            onPressed: _send,
          )
        else
          AmansiIconButton(
            key: ChatComposer.recordKey,
            icon: AmansiIcons.microphone,
            tooltip: strings.recordVoice,
            color: AmansiColors.primary,
            onPressed: _record,
          ),
      ],
    );
  }
}
