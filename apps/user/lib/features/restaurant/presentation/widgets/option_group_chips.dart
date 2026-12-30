import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/option_dto.dart';
import '../../data/option_group_dto.dart';
import '../option_group_rule.dart';

class OptionGroupChips extends StatelessWidget {
  const OptionGroupChips({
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

  bool _canToggle(OptionDto option) =>
      group.isSingleChoice || selection.isSelected(option.id) || selection.canSelectMore(group);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final toggle = onToggle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                group.name,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            Flexible(
              child: AmansiStatusPill(
                label: group.required ? l10n.requiredOptionLabel : l10n.optionalOptionLabel,
                tone: AmansiStatusTone.neutral,
              ),
            ),
          ],
        ),
        Text(optionGroupRule(l10n, group), style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
        const SizedBox(height: AmansiSpacing.s),
        Wrap(
          spacing: AmansiSpacing.s,
          runSpacing: AmansiSpacing.s,
          children: [
            for (final option in group.options)
              AmansiOptionChip(
                key: ValueKey(option.id),
                label: option.name,
                extra: option.priceDelta.amountMinorUnits > 0
                    ? l10n.priceDeltaLabel(option.priceDelta.format(localeName))
                    : null,
                selected: selection.isSelected(option.id),
                onTap: toggle == null || !_canToggle(option) ? null : () => toggle(option),
              ),
          ],
        ),
      ],
    );
  }
}
