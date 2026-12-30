import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/restaurant_menu.dart';
import 'restaurant_menu_controller.dart';

final menuProvider = AsyncNotifierProvider.autoDispose<RestaurantMenuController, RestaurantMenu>(
  RestaurantMenuController.new,
);
