import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_counterpart.dart';
import '../models/chat_role.dart';

class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.counterpart, this.size = 44, this.showOnline = false});

  static const supportKey = Key('chat_support_avatar');
  static const onlineKey = Key('chat_online_dot');

  final ChatCounterpart counterpart;
  final double size;
  final bool showOnline;

  AmansiIconData get _placeholder => switch (counterpart.role) {
    ChatRole.vendor => AmansiIcons.restaurant,
    ChatRole.rider => AmansiIcons.rider,
    _ => AmansiIcons.profile,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          counterpart.role == ChatRole.support
              ? Container(
                  key: supportKey,
                  width: size,
                  height: size,
                  padding: EdgeInsets.all(size * 0.2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AmansiColors.surface,
                    border: Border.all(color: AmansiColors.shimmerBase),
                  ),
                  child: AmansiLogo(height: size * 0.6),
                )
              : AmansiAvatar(
                  imageUrl: counterpart.avatarUrl,
                  size: size,
                  backgroundColor: AmansiColors.surfaceMuted,
                  placeholder: _placeholder,
                ),
          if (showOnline && counterpart.online)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                key: onlineKey,
                width: size * 0.26,
                height: size * 0.26,
                decoration: BoxDecoration(
                  color: AmansiColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AmansiColors.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
