import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/location_offers_dto.dart';
import '../../data/new_restaurant_dto.dart';

final newRestaurantsProvider = FutureProvider.autoDispose<List<NewRestaurantDto>>((ref) async {
  final position = (await ref.watch(browsingLocationProvider.future)).position;
  if (position == null) return const [];
  return ref
      .watch(promotionsRepositoryProvider)
      .newRestaurants(latitude: position.latitude, longitude: position.longitude);
});

final newRestaurantOffersProvider = FutureProvider.autoDispose<Map<String, LocationOffersDto>>((ref) async {
  final restaurants = await ref.watch(newRestaurantsProvider.future);
  return ref.watch(promotionsRepositoryProvider).offersAt([
    for (final restaurant in restaurants) restaurant.location.id,
  ]);
});
