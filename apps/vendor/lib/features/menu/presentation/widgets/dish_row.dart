import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import 'dish_availability_switch.dart';

class DishRow extends StatelessWidget {
  const DishRow({super.key, required this.dish, required this.onTap});

  static const _soldOutOpacity = 0.45;

  final Dish dish;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = dish.available;
    return AmansiDishTile(
      name: dish.name,
      note: available ? l10n.dishChoiceCount(dish.choices.length) : l10n.dishSoldOut,
      noteColor: available ? AmansiColors.textMuted : AmansiColors.messageError,
      imageUrl: dish.photos.firstOrNull?.url,
      imageOpacity: available ? 1 : _soldOutOpacity,
      amount: dish.price.formatAmount(l10n.localeName),
      symbol: dish.price.symbol,
      onTap: onTap,
      action: DishAvailabilitySwitch(dish: dish),
    );
  }
}
