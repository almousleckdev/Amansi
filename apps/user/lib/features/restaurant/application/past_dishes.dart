import '../data/menu_product_dto.dart';
import '../data/restaurant_menu_dto.dart';
import 'draft_dish.dart';
import 'item_selection.dart';
import 'past_dish.dart';

class PastDishes {
  const PastDishes({required this.available, required this.missing});

  factory PastDishes.onTodaysMenu(List<PastDish> chosen, RestaurantMenuDto menu) {
    final products = {for (final product in menu.allProducts) product.id: product};
    final available = <DraftDish>[];
    final missing = <String>[];
    for (final item in chosen) {
      final product = products[item.productId];
      final dish = product == null ? null : _atTodaysPrice(item, product);
      dish == null ? missing.add(item.name) : available.add(dish);
    }
    return PastDishes(available: available, missing: missing);
  }

  static DraftDish? _atTodaysPrice(PastDish item, MenuProductDto product) {
    final selection = ItemSelection(product);
    for (final group in product.optionGroups) {
      for (final option in group.options) {
        if (item.optionIds.contains(option.id)) selection.toggle(group, option.id);
      }
    }
    final keepsEveryChoice = item.optionIds.every(selection.isSelected);
    return keepsEveryChoice && selection.isValid
        ? DraftDish.fromSelection(selection).withQuantity(item.quantity)
        : null;
  }

  static const none = PastDishes(available: [], missing: []);

  final List<DraftDish> available;
  final List<String> missing;

  int get count => available.fold(0, (sum, dish) => sum + dish.quantity);
}
