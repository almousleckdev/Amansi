import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../promotions/data/dish_promotion_dto.dart';
import '../data/menu_product_dto.dart';

class SetMenu {
  const SetMenu._(this.promotion, this.dishes);

  static List<SetMenu> among(List<DishPromotionDto> promotions, Iterable<MenuProductDto> products) {
    final productOf = {for (final product in products) product.id: product};
    return [
      for (final promotion in promotions)
        if (promotion.kind == DiscountKind.setPrice && promotion.itemIds.every(productOf.containsKey))
          SetMenu._(promotion, [for (final id in promotion.itemIds) productOf[id]!]),
    ].where((menu) => menu.priceOfDishes > menu.promotion.value).toList();
  }

  final DishPromotionDto promotion;
  final List<MenuProductDto> dishes;

  int get priceOfDishes => dishes.fold(0, (sum, dish) => sum + dish.price.amountMinorUnits);

  MoneyDto get price => _inCurrencyOfDishes(promotion.value);

  MoneyDto get formerPrice => _inCurrencyOfDishes(priceOfDishes);

  MoneyDto _inCurrencyOfDishes(int amount) => MoneyDto(amountMinorUnits: amount, currency: dishes.first.price.currency);
}
