import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/restaurant_menu_dto.dart';

final restaurantMenuProvider =
    FutureProvider.autoDispose.family<RestaurantMenuDto, String>((ref, locationId) async {
  final address = await ref.watch(selectedAddressProvider.future);
  return ref.read(storefrontRepositoryProvider).fetchMenu(
        locationId,
        latitude: address?.latitude,
        longitude: address?.longitude,
      );
});
