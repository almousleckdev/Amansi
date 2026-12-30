import 'package:flutter/widgets.dart';

import '../data/dish_option.dart';

class OptionDraft {
  OptionDraft({DishOption? option})
    : name = TextEditingController(text: option?.name),
      extraPrice = TextEditingController(text: _priceText(option));

  final TextEditingController name;
  final TextEditingController extraPrice;

  static String? _priceText(DishOption? option) {
    final amount = option?.extraPrice.amountMinorUnits ?? 0;
    return amount == 0 ? null : amount.toString();
  }

  void addListener(VoidCallback listener) {
    name.addListener(listener);
    extraPrice.addListener(listener);
  }

  void dispose() {
    name.dispose();
    extraPrice.dispose();
  }
}
