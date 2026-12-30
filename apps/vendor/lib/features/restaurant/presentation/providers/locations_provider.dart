import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/restaurant_location.dart';
import 'locations_controller.dart';

final locationsProvider = AsyncNotifierProvider.autoDispose<LocationsController, List<RestaurantLocation>>(
  LocationsController.new,
);
