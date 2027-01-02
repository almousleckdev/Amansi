import '../dish_choices.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/data/dish.dart';
import '../../data/loyalty_programme.dart';
import '../loyalty_draft.dart';

class LoyaltyRulesCard extends StatelessWidget {
  const LoyaltyRulesCard({super.key, required this.draft, required this.saved, required this.dishes});

  static const _amounts = [0, 1000, 2000, 3000, 4000, 5000, 7500, 10000, 15000, 20000];

  final LoyaltyDraft draft;
  final LoyaltyProgramme? saved;
  final List<Dish> dishes;

  List<AmansiChoice<int>> _amountChoices(AppLocalizations l10n) => [
    for (final amount in {..._amounts, draft.minimum}.toList()..sort())
      AmansiChoice(
        value: amount,
        label: amount == 0
            ? l10n.noMinimumAmount
            : MoneyDto(amountMinorUnits: amount, currency: 'XOF').format(l10n.localeName),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final keepsTheSavedDish = draft.dishId == saved?.dishId;
    return AmansiSectionCard(
      title: l10n.cardRulesTitle,
      child: Column(
        children: [
          AmansiPickerRow<int>(
            icon: AmansiIcons.check,
            label: l10n.visitsForGiftLabel,
            choices: [
              for (var visits = LoyaltyProgramme.fewestVisits; visits <= LoyaltyProgramme.mostVisits; visits++)
                AmansiChoice(value: visits, label: l10n.visitsCount(visits)),
            ],
            selected: draft.visits,
            emptyLabel: '',
            doneLabel: l10n.doneAction,
            onChosen: draft.chooseVisits,
          ),
          const AmansiDivider(),
          AmansiPickerRow<int>(
            icon: AmansiIcons.wallet,
            label: l10n.minimumAmountLabel,
            choices: _amountChoices(l10n),
            selected: draft.minimum,
            emptyLabel: l10n.noMinimumAmount,
            doneLabel: l10n.doneAction,
            onChosen: draft.chooseMinimum,
          ),
          const AmansiDivider(),
          AmansiPickerRow<String>(
            icon: AmansiIcons.gift,
            label: l10n.giftDishLabel,
            choices: dishes.where((dish) => dish.available).toChoices(l10n.localeName),
            selected: draft.dishId,
            valueLabel: keepsTheSavedDish ? saved?.dishName : null,
            emptyLabel: l10n.chooseDishValue,
            doneLabel: l10n.doneAction,
            onChosen: draft.chooseDish,
          ),
        ],
      ),
    );
  }
}
