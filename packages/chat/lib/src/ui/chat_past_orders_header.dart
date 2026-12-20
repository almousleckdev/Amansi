import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatPastOrdersHeader extends StatelessWidget {
  const ChatPastOrdersHeader({super.key, required this.label, required this.expanded, required this.onTap});

  static const headerKey = Key('chat_past_orders_header');

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      key: headerKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s + 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AmansiColors.textMuted),
              ),
            ),
            AmansiIcon(
              expanded ? AmansiIcons.chevronUp : AmansiIcons.chevronDown,
              size: 20,
              color: AmansiColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
