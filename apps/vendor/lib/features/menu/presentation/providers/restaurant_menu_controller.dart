import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/refreshable_controller.dart';
import '../../data/dish.dart';
import '../../data/restaurant_menu.dart';

class RestaurantMenuController extends RefreshableController<RestaurantMenu> {
  @override
  Future<RestaurantMenu> load() => ref.read(menuRepositoryProvider).fetch();

  Future<void> setAvailable(Dish dish, {required bool available}) => change(
    () => ref.read(menuRepositoryProvider).setAvailable(dish.id, available: available),
    (menu) => menu.withAvailability(dish.id, available: available),
  );
}
