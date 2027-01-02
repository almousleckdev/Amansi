import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class OccasionTile extends StatelessWidget {
  const OccasionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final AmansiIconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          alignment: AlignmentDirectional.topStart,
          padding: const EdgeInsets.all(AmansiSpacing.m),
          decoration: BoxDecoration(
            color: selected
                ? Color.alphaBlend(AmansiColors.primary.withValues(alpha: 0.12), AmansiColors.surface)
                : AmansiColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AmansiSpacing.xs,
            children: [
              AmansiIcon(icon, color: AmansiColors.primary),
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(hint, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
