import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../core/widgets/chip_choice.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/discount_kind.dart';
import '../drafts/discount_draft.dart';
import '../words/offer_amount.dart';
import 'limit_field.dart';

class DiscountSection extends StatelessWidget {
  const DiscountSection({super.key, required this.draft});

  static final _percentFormatters = [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}([.,]\d{0,2})?'))];

  final DiscountDraft draft;

  String? _problem(AppLocalizations l10n) {
    if (draft.isValueZero) return l10n.amountAboveZero;
    return draft.isPercentageTooHigh ? l10n.percentageTooHigh : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final percentage = draft.isPercentage;
    return ApplicationSection(
      title: l10n.offerDiscountSection,
      children: [
        ChipChoice(
          label: l10n.discountKindLabel,
          choices: DiscountKind.values,
          describe: (kind) => switch (kind) {
            DiscountKind.percentage => l10n.percentageChoice,
            DiscountKind.fixed => l10n.fixedChoice,
          },
          isSelected: (kind) => kind == draft.kind,
          onSelected: draft.chooseKind,
        ),
        ApplicationLabel(
          label: percentage ? l10n.percentageLabel : l10n.discountAmountLabel,
          child: ApplicationTextField(
            controller: draft.value,
            hint: '0',
            keyboardType: TextInputType.numberWithOptions(decimal: percentage),
            inputFormatters: percentage ? _percentFormatters : wholeAmountFormatters,
            unit: percentage ? '%' : offerCurrencySymbol,
            error: _problem(l10n),
          ),
        ),
        if (percentage) LimitField(label: l10n.maxDiscountLabel, field: draft.maxDiscount, unit: offerCurrencySymbol),
        LimitField(
          label: l10n.minimumOrderLabel,
          field: draft.minimumOrder,
          hint: l10n.noMinimum,
          unit: offerCurrencySymbol,
        ),
        MutedNote(l10n.discountCostNote),
      ],
    );
  }
}
