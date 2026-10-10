import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../strings/chat_strings.dart';

class ChatTypingLabel extends StatelessWidget {
  const ChatTypingLabel({super.key});

  static const labelKey = Key('chat_typing_label');

  @override
  Widget build(BuildContext context) {
    return Text(
      ChatStrings.of(context).typing,
      key: labelKey,
      maxLines: 1,
      style: const TextStyle(color: AmansiColors.success, fontSize: 11, fontWeight: FontWeight.w500),
    );
  }
}
