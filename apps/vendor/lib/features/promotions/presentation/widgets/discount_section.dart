import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/forms/whole_amount.dart';
import '../../../../core/widgets/chip_choice.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../drafts/discount_draft.dart';
import '../words/offer_amount.dart';

class DiscountSection extends StatefulWidget {
  const DiscountSection({super.key, required this.draft});

  final DiscountDraft draft;

  @override
  State<DiscountSection> createState() => _DiscountSectionState();
}

class _DiscountSectionState extends State<DiscountSection> {
  static const _usualPercentages = ['10', '20', '30'];
  static const _another = '';
  static final _percentFormatters = [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}([.,]\d{0,2})?'))];

  late bool _writes = _isUnusual;

  DiscountDraft get _draft => widget.draft;

  bool get _isUnusual => _draft.value.text.isNotEmpty && !_usualPercentages.contains(_draft.value.text);

  String? _problem(AppLocalizations l10n) {
    if (_draft.isValueZero) return l10n.amountAboveZero;
    return _draft.isPercentageTooHigh ? l10n.percentageTooHigh : null;
  }

  void _choosePercentage(String percentage) {
    setState(() => _writes = percentage == _another);
    _draft.value.text = percentage;
  }

  void _chooseKind(DiscountKind kind) {
    setState(() => _writes = false);
    _draft.chooseKind(kind);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final percentage = _draft.isPercentage;
    return ApplicationSection(
      title: l10n.offerDiscountSection,
      children: [
        ChipChoice(
          label: l10n.discountKindLabel,
          choices: _draft.availableKinds,
          describe: (kind) => switch (kind) {
            DiscountKind.percentage => l10n.percentageChoice,
            DiscountKind.fixed => l10n.fixedChoice,
            DiscountKind.oneFree => l10n.oneFreeChoice,
            DiscountKind.setPrice => l10n.setMenuChoice,
          },
          isSelected: (kind) => kind == _draft.kind,
          onSelected: _chooseKind,
        ),
        if (percentage)
          ChipChoice(
            label: l10n.percentageLabel,
            choices: const [..._usualPercentages, _another],
            describe: (value) => value == _another ? l10n.anotherPercentage : l10n.minusPercent(value),
            isSelected: (value) => value == _another ? _writes : !_writes && value == _draft.value.text,
            onSelected: _choosePercentage,
          ),
        if (_draft.asksValue && (!percentage || _writes))
          ApplicationLabel(
            label: switch (_draft.kind) {
              DiscountKind.percentage => l10n.percentageLabel,
              DiscountKind.setPrice => l10n.setMenuPriceLabel,
              _ => l10n.discountAmountLabel,
            },
            child: ApplicationTextField(
              controller: _draft.value,
              hint: '0',
              keyboardType: TextInputType.numberWithOptions(decimal: percentage),
              inputFormatters: percentage ? _percentFormatters : wholeAmountFormatters,
              unit: percentage ? '%' : offerCurrencySymbol,
              error: _problem(l10n),
            ),
          ),
        if (_draft.kind == DiscountKind.oneFree) MutedNote(l10n.oneFreeNote),
        if (_draft.kind == DiscountKind.setPrice) MutedNote(l10n.setMenuNote),
        MutedNote(l10n.discountCostNote),
      ],
    );
  }
}
