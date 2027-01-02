import 'dish_choices.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../menu/data/dish.dart';

Future<Dish?> askGiftReplacement(BuildContext context, Dish gift, List<Dish> dishes) async {
  final l10n = AppLocalizations.of(context);
  final worthAsMuch = [
    for (final dish in dishes)
      if (dish.available && dish.id != gift.id && dish.price.amountMinorUnits >= gift.price.amountMinorUnits) dish,
  ];
  if (worthAsMuch.isEmpty) {
    showAmansiMessage(
      context,
      '${l10n.replaceGiftTitle}. ${l10n.noGiftReplacementMessage}',
      tone: AmansiMessageTone.error,
    );
    return null;
  }
  final willing = await showAmansiConfirmationDialog(
    context: context,
    title: l10n.replaceGiftTitle,
    content: l10n.replaceGiftMessage,
    confirmText: l10n.chooseDishValue,
    cancelText: l10n.cancelAction,
  );
  if (!willing || !context.mounted) return null;
  final chosen = await showAmansiListPicker<String>(
    context: context,
    title: l10n.giftDishLabel,
    choices: worthAsMuch.toChoices(l10n.localeName),
    selected: null,
    doneLabel: l10n.doneAction,
  );
  return worthAsMuch.where((dish) => dish.id == chosen).firstOrNull;
}
