import 'package:amansi_design_system/amansi_design_system.dart';

import '../../menu/data/dish.dart';

extension DishChoices on Iterable<Dish> {
  List<AmansiChoice<String>> toChoices(String localeName) => [
    for (final dish in this) AmansiChoice(value: dish.id, label: '${dish.name}, ${dish.price.format(localeName)}'),
  ];
}
