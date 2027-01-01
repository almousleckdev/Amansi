import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_dish.dart';

class TableDishes extends StatelessWidget {
  const TableDishes({super.key, required this.dishes, this.showPrices = true});

  final List<TableDish> dishes;
  final bool showPrices;

  @override
  Widget build(BuildContext context) {
    final locale = TableOrderStrings.of(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final dish in dishes)
          AmansiDishLine(
            quantity: '${dish.quantity} ×',
            name: dish.name,
            options: dish.options,
            price: showPrices ? dish.total.formatAmount(locale) : null,
          ),
      ],
    );
  }
}
