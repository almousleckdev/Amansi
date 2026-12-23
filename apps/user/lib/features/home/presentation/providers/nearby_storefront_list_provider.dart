import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/current_device_location_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/storefront_location_dto.dart';

class NearbyStorefrontListNotifier extends AutoDisposeAsyncNotifier<List<StorefrontLocationDto>> {
  @override
  Future<List<StorefrontLocationDto>> build() async {
    final address = await ref.watch(selectedAddressProvider.future);
    var latitude = address?.latitude;
    var longitude = address?.longitude;
    if (latitude == null || longitude == null) {
      final current = await ref.watch(currentDeviceLocationProvider.future);
      latitude = current?.latitude;
      longitude = current?.longitude;
    }
    return ref.read(storefrontRepositoryProvider).listNearby(latitude: latitude, longitude: longitude);
  }
}

final nearbyStorefrontListProvider =
    AsyncNotifierProvider.autoDispose<NearbyStorefrontListNotifier, List<StorefrontLocationDto>>(
      NearbyStorefrontListNotifier.new,
    );
