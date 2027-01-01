import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/restaurant_location.dart';
import 'locations_provider.dart';

final locationProvider = Provider.autoDispose.family<RestaurantLocation?, String>(
  (ref, id) => ref.watch(locationsProvider).valueOrNull?.where((location) => location.id == id).firstOrNull,
);
