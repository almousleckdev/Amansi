import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/storefront_location_dto.dart';

class NearbyStorefrontListNotifier extends AutoDisposeAsyncNotifier<List<StorefrontLocationDto>> {
  @override
  Future<List<StorefrontLocationDto>> build() async {
    final address = await ref.watch(selectedAddressProvider.future);
    return ref.read(storefrontRepositoryProvider).listNearby(
          latitude: address?.latitude,
          longitude: address?.longitude,
        );
  }
}

final nearbyStorefrontListProvider = AsyncNotifierProvider.autoDispose<
    NearbyStorefrontListNotifier, List<StorefrontLocationDto>>(
  NearbyStorefrontListNotifier.new,
);
