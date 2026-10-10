import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatOrderSeparator extends StatelessWidget {
  const ChatOrderSeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.m),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AmansiColors.shimmerBase, height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s),
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AmansiColors.textMuted),
            ),
          ),
          const Expanded(child: Divider(color: AmansiColors.shimmerBase, height: 1)),
        ],
      ),
    );
  }
}
