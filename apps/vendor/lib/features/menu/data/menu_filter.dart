import 'dish.dart';

enum MenuFilter {
  all,
  available,
  soldOut;

  bool accepts(Dish dish) => switch (this) {
    all => true,
    available => dish.available,
    soldOut => !dish.available,
  };
}
