import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/dish_selection.dart';

class ChosenDishesSection extends StatelessWidget {
  const ChosenDishesSection({
    super.key,
    required this.title,
    required this.dishes,
    required this.onAdd,
    required this.onRemove,
    this.subtitle,
    this.totalLabel,
  });

  final String title;
  final String? subtitle;
  final String? totalLabel;
  final DishSelection dishes;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BookingDishesCard(
      title: title,
      subtitle: subtitle,
      trailing: AmansiTextButton(label: l10n.bookingAddDishAction, onPressed: onAdd),
      totalLabel: totalLabel,
      total: dishes.total?.format(l10n.localeName),
      lines: [
        for (final (index, dish) in dishes.lines.indexed)
          AmansiDishLine(
            quantity: '${dish.quantity} ×',
            name: dish.productName,
            options: dish.optionNames,
            price: dish.lineTotal.format(l10n.localeName),
            trailing: AmansiIconButton(
              icon: AmansiIcons.delete,
              color: AmansiColors.danger,
              size: 20,
              tooltip: l10n.bookingRemoveDishAction,
              onPressed: () => onRemove(index),
            ),
          ),
      ],
    );
  }
}
