import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/option_group_dto.dart';
import '../../data/option_dto.dart';
import '../option_group_rule.dart';

class OptionGroupCard extends StatelessWidget {
  const OptionGroupCard({
    super.key,
    required this.group,
    required this.selection,
    required this.localeName,
    required this.onToggle,
  });

  final OptionGroupDto group;
  final ItemSelection selection;
  final String localeName;
  final void Function(OptionDto option)? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        optionGroupRule(l10n, group),
                        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                if (group.required)
                  AmansiStatusPill(label: l10n.requiredOptionLabel, tone: AmansiStatusTone.neutral)
                else
                  Text(l10n.optionalOptionLabel, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          for (final option in group.options) ...[
            const AmansiDivider(),
            AmansiSelectionTile(
              title: option.name,
              trailingText: option.priceDelta.amountMinorUnits > 0
                  ? l10n.priceDeltaLabel(option.priceDelta.format(localeName))
                  : null,
              selected: selection.isSelected(option.id),
              multiple: !group.isSingleChoice,
              onChanged: onToggle == null ? null : () => onToggle!(option),
            ),
          ],
        ],
      ),
    );
  }
}
