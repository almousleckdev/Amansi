import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/dish_selection.dart';

class BookingDishesSection extends StatelessWidget {
  const BookingDishesSection({super.key, required this.dishes, required this.onAdd, required this.onRemove});

  final DishSelection dishes;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BookingDishesCard(
      title: l10n.bookingDishesTitle,
      subtitle: l10n.bookingDishesHint,
      trailing: AmansiTextButton(label: l10n.bookingAddDishAction, onPressed: onAdd),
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
