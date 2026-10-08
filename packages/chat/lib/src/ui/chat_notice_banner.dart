import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatNoticeBanner extends StatelessWidget {
  const ChatNoticeBanner({super.key, required this.text});

  static const bannerKey = Key('chat_notice_banner');

  final String text;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        key: bannerKey,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.m - 2),
        decoration: const BoxDecoration(
          color: AmansiColors.surfaceMuted,
          border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
        ),
        child: Row(
          children: [
            const AmansiIcon(AmansiIcons.info, size: 16, color: AmansiColors.textMuted),
            const SizedBox(width: AmansiSpacing.s),
            Expanded(
              child: Text(text, style: const TextStyle(fontSize: 12.5, color: AmansiColors.textMuted)),
            ),
          ],
        ),
      ),
    );
  }
}
