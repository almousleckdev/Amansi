import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../restaurant/application/dish_selection.dart';
import '../../../restaurant/application/draft_dish.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../application/table_basket.dart';

class TableBasketController extends FamilyNotifier<TableBasket, String> {
  @override
  TableBasket build(String arg) {
    ref.listen(isSignedInProvider, (was, now) {
      if (was == true && !now) ref.invalidateSelf();
    });
    return _holding(DishSelection());
  }

  TableBasket _holding(DishSelection dishes) =>
      TableBasket(dishes: dishes, requestId: ref.read(requestIdGeneratorProvider).next());

  void _change(void Function(DishSelection dishes) change) {
    final dishes = state.dishes.copy();
    change(dishes);
    state = _holding(dishes);
  }

  void add(DraftDish dish) => _change((dishes) => dishes.add(dish));

  void takeOne(String productId) => _change((dishes) => dishes.takeOne(productId));

  void removeAt(int index) => _change((dishes) => dishes.removeAt(index));

  void clear() => state = _holding(DishSelection());

  void renewRequest() => state = _holding(state.dishes);
}
