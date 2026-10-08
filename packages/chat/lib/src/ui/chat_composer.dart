import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/chat_image_picker_provider.dart';
import '../state/chat_image_source.dart';
import '../strings/chat_strings.dart';

class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({super.key, required this.onSend, required this.onImage, required this.onTyping});

  static const inputKey = Key('chat_composer_input');
  static const sendKey = Key('chat_composer_send');
  static const attachKey = Key('chat_composer_attach');

  final void Function(String text) onSend;
  final void Function(String path) onImage;
  final VoidCallback onTyping;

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

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.s, AmansiSpacing.s),
        decoration: const BoxDecoration(
          color: AmansiColors.surface,
          border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
        ),
        child: Row(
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
            AmansiIconButton(
              key: ChatComposer.sendKey,
              icon: AmansiIcons.send,
              tooltip: strings.sendTooltip,
              color: _hasText ? AmansiColors.primary : AmansiColors.shimmerBase,
              onPressed: _hasText ? _send : null,
            ),
          ],
        ),
      ),
    );
  }
}
