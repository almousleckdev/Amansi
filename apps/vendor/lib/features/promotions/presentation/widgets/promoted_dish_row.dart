import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../menu/data/dish.dart';

class PromotedDishRow extends StatelessWidget {
  const PromotedDishRow({super.key, required this.dish, required this.selected, required this.onTap});

  final Dish dish;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiDishTile(
      name: dish.name,
      note: dish.available ? null : l10n.dishSoldOut,
      imageUrl: dish.photos.firstOrNull?.url,
      amount: dish.price.formatAmount(l10n.localeName),
      symbol: dish.price.symbol,
      onTap: onTap,
      action: AmansiCheckMark(selected: selected),
    );
  }
}
