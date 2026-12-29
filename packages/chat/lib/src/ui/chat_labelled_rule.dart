import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatLabelledRule extends StatelessWidget {
  const ChatLabelledRule({
    super.key,
    required this.label,
    this.textColor = AmansiColors.textMuted,
    this.lineColor = AmansiColors.shimmerBase,
  });

  final String label;
  final Color textColor;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: lineColor, height: 1));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.m),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s),
            child: Text(
              label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
