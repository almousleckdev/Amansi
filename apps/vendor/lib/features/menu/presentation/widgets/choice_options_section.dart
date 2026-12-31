import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../choice_draft.dart';
import '../../../../core/forms/whole_amount.dart';

class ChoiceOptionsSection extends StatelessWidget {
  const ChoiceOptionsSection({super.key, required this.draft});

  static const _priceWidth = 116.0;

  final ChoiceDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.choiceOptionsTitle,
      children: [
        Text(l10n.choiceOptionsMessage, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
        for (final option in draft.options)
          Row(
            key: ObjectKey(option),
            children: [
              Expanded(
                child: ApplicationTextField(
                  controller: option.name,
                  hint: l10n.optionNameHint,
                  inputFormatters: [LengthLimitingTextInputFormatter(ChoiceDraft.longestName)],
                ),
              ),
              const SizedBox(width: AmansiSpacing.s),
              SizedBox(
                width: _priceWidth,
                child: ApplicationTextField(
                  controller: option.extraPrice,
                  hint: l10n.optionPriceHint,
                  keyboardType: TextInputType.number,
                  inputFormatters: wholeAmountFormatters,
                  unit: '+ ${MoneyDto.zero(draft.currency).symbol}',
                ),
              ),
              AmansiIconButton(
                icon: AmansiIcons.delete,
                tooltip: l10n.removeOptionAction,
                color: draft.canRemoveOption ? AmansiColors.textPrimary : AmansiColors.shimmerBase,
                onPressed: draft.canRemoveOption ? () => draft.removeOption(option) : null,
              ),
            ],
          ),
        AmansiButton(
          label: l10n.addOptionAction,
          secondary: true,
          pill: true,
          foregroundColor: AmansiColors.primary,
          onPressed: draft.addOption,
        ),
      ],
    );
  }
}
