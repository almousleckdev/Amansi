import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ChatDaySeparator extends StatelessWidget {
  const ChatDaySeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(10)),
          child: Text(label, style: const TextStyle(fontSize: 11, color: AmansiColors.textMuted)),
        ),
      ),
    );
  }
}
