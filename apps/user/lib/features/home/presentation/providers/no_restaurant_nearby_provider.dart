import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'nearby_storefront_list_provider.dart';

final noRestaurantNearbyProvider = Provider.autoDispose<bool>((ref) {
  return ref.watch(nearbyStorefrontListProvider).valueOrNull?.isEmpty ?? false;
});
