import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'choose_options_button.dart';
import 'menu_product_tile.dart';

class DishQuantityAction extends StatelessWidget {
  const DishQuantityAction({
    super.key,
    required this.hasChoices,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    required this.onChoose,
  });

  final bool hasChoices;
  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    if (hasChoices) {
      return AmansiBadged(
        count: quantity,
        child: ChooseOptionsButton(onPressed: onChoose),
      );
    }
    if (quantity == 0) {
      return AmansiAddButton(onPressed: onAdd, diameter: MenuProductTile.addButtonSize, iconSize: 20, accent: true);
    }
    return AmansiQuantityStepper(
      compact: true,
      accent: true,
      quantity: quantity,
      onIncrement: onAdd,
      onDecrement: onRemove,
    );
  }
}
