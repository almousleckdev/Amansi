import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../strings/chat_strings.dart';
import 'chat_image_viewer_screen.dart';

class ChatMessageImage extends StatelessWidget {
  const ChatMessageImage({super.key, required this.message});

  static const side = 200.0;
  static const radius = 12.0;

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final url = message.imageUrl;
    final local = message.localImagePath;
    final Widget image = url != null
        ? Image.network(
            url,
            width: side,
            height: side,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _unavailable(context),
          )
        : local != null
        ? Image.file(
            File(local),
            width: side,
            height: side,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _unavailable(context),
          )
        : _unavailable(context);
    return AmansiTappable(
      onTap: url == null
          ? null
          : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChatImageViewerScreen(url: url))),
      child: ClipRRect(borderRadius: BorderRadius.circular(radius), child: image),
    );
  }

  Widget _unavailable(BuildContext context) {
    return Container(
      width: side,
      height: side / 2,
      color: AmansiColors.surfaceMuted,
      alignment: Alignment.center,
      child: Text(
        ChatStrings.of(context).imageUnavailable,
        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
      ),
    );
  }
}
