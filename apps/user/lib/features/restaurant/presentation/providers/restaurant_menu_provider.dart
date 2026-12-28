import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/restaurant_menu_dto.dart';

final restaurantMenuProvider = FutureProvider.autoDispose.family<RestaurantMenuDto, String>((ref, locationId) async {
  final position = (await ref.watch(browsingLocationProvider.future)).position;
  return ref
      .read(storefrontRepositoryProvider)
      .fetchMenu(locationId, latitude: position?.latitude, longitude: position?.longitude);
});
