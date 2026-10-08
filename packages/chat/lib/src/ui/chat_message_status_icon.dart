import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/chat_message_status.dart';
import '../models/chat_send_state.dart';

class ChatMessageStatusIcon extends StatelessWidget {
  const ChatMessageStatusIcon({super.key, required this.message, this.onLightBackground = false});

  static const sendingKey = Key('chat_status_sending');
  static const failedKey = Key('chat_status_failed');
  static const sentKey = Key('chat_status_sent');
  static const deliveredKey = Key('chat_status_delivered');
  static const readKey = Key('chat_status_read');

  final ChatMessage message;
  final bool onLightBackground;

  static const _size = 13.0;

  @override
  Widget build(BuildContext context) {
    final muted = onLightBackground ? AmansiColors.textMuted : Colors.white70;
    return switch (message.sendState) {
      ChatSendState.sending => AmansiIcon(AmansiIcons.time, key: sendingKey, size: _size, color: muted),
      ChatSendState.failed => const AmansiIcon(
        AmansiIcons.error,
        key: failedKey,
        size: _size,
        color: AmansiColors.danger,
      ),
      ChatSendState.sent => switch (message.status) {
        ChatMessageStatus.sent => AmansiIcon(AmansiIcons.check, key: sentKey, size: _size, color: muted),
        ChatMessageStatus.delivered => _double(deliveredKey, muted),
        ChatMessageStatus.read => _double(readKey, onLightBackground ? AmansiColors.success : const Color(0xFF86EFAC)),
      },
    };
  }

  Widget _double(Key key, Color color) {
    return SizedBox(
      key: key,
      width: _size + 6,
      height: _size,
      child: Stack(
        children: [
          AmansiIcon(AmansiIcons.check, size: _size, color: color),
          Positioned(
            left: 6,
            child: AmansiIcon(AmansiIcons.check, size: _size, color: color),
          ),
        ],
      ),
    );
  }
}
