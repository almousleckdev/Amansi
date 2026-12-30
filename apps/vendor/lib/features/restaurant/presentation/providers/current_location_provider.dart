import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/restaurant_location.dart';
import 'locations_provider.dart';
import 'selected_location_id_provider.dart';

final currentLocationProvider = Provider.autoDispose<RestaurantLocation?>((ref) {
  final locations = ref.watch(locationsProvider).valueOrNull ?? const <RestaurantLocation>[];
  final chosen = ref.watch(selectedLocationIdProvider);
  return locations.where((location) => location.id == chosen).firstOrNull ?? locations.firstOrNull;
});
