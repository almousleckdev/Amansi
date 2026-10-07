import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../data/location_offers_dto.dart';

final locationOffersProvider = FutureProvider.autoDispose.family<LocationOffersDto, String>((ref, locationId) async {
  final offers = await ref.watch(promotionsRepositoryProvider).offersAt([locationId]);
  return offers[locationId] ?? LocationOffersDto.none;
});

final nearbyOffersProvider = FutureProvider.autoDispose<Map<String, LocationOffersDto>>((ref) async {
  final locations = await ref.watch(nearbyStorefrontListProvider.future);
  if (locations.isEmpty) return const {};
  return ref.watch(promotionsRepositoryProvider).offersAt([for (final location in locations) location.id]);
});
