import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class HighlightedNote extends StatelessWidget {
  const HighlightedNote({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: AmansiSpacing.s),
    padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
    decoration: BoxDecoration(
      color: AmansiColors.accent.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AmansiIcon(AmansiIcons.note, size: 18, color: AmansiColors.messageWarning),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Text(
            note,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.messageWarning),
          ),
        ),
      ],
    ),
  );
}
