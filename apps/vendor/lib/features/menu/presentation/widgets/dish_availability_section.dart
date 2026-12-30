import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import 'dish_availability_switch.dart';

class DishAvailabilitySection extends StatelessWidget {
  const DishAvailabilitySection({super.key, required this.dish});

  final Dish dish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: dish.available ? l10n.dishAvailableTitle : l10n.dishSoldOut,
      trailing: DishAvailabilitySwitch(dish: dish),
      child: Text(
        dish.available ? l10n.dishAvailableMessage : l10n.dishSoldOutMessage,
        style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
      ),
    );
  }
}
