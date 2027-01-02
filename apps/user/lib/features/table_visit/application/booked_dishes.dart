import 'package:amansi_bookings/amansi_bookings.dart';

import '../../restaurant/application/draft_dish.dart';
import '../../restaurant/application/item_selection.dart';
import '../../restaurant/data/menu_product_dto.dart';
import '../../restaurant/data/restaurant_menu_dto.dart';

class BookedDishes {
  const BookedDishes({required this.available, required this.missing});

  factory BookedDishes.onTodaysMenu(List<BookingItemDto> chosen, RestaurantMenuDto menu) {
    final products = {for (final product in menu.allProducts) product.id: product};
    final available = <DraftDish>[];
    final missing = <String>[];
    for (final item in chosen) {
      final product = products[item.productId];
      final dish = product == null ? null : _atTodaysPrice(item, product);
      dish == null ? missing.add(item.productName) : available.add(dish);
    }
    return BookedDishes(available: available, missing: missing);
  }

  static DraftDish? _atTodaysPrice(BookingItemDto item, MenuProductDto product) {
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

  static const none = BookedDishes(available: [], missing: []);

  final List<DraftDish> available;
  final List<String> missing;

  int get count => available.fold(0, (sum, dish) => sum + dish.quantity);
}
