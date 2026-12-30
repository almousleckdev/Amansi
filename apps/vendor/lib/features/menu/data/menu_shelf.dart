import 'dish.dart';

class MenuShelf {
  const MenuShelf({required this.id, required this.name, required this.dishes});

  static const withoutSectionId = 'without-section';

  final String id;
  final String? name;
  final List<Dish> dishes;
}
