import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ChatNotePill extends StatelessWidget {
  const ChatNotePill({super.key, required this.icon, required this.label});

  final AmansiIconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: AmansiSpacing.s, horizontal: AmansiSpacing.m),
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmansiIcon(icon, size: 18, color: AmansiColors.messageWarning),
          const SizedBox(width: AmansiSpacing.s),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AmansiColors.messageWarning),
            ),
          ),
        ],
      ),
    ),
  );
}
