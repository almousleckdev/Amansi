import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../occasion_idea.dart';
import '../words/occasion_words.dart';

class OccasionTile extends StatelessWidget {
  const OccasionTile({super.key, required this.idea, required this.selected, required this.onTap});

  final OccasionIdea idea;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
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
              AmansiIcon(idea.icon, color: AmansiColors.primary),
              Text(idea.title(l10n), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(idea.hint(l10n), style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
