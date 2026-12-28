import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/storefront_location_dto.dart';

class NearbyStorefrontListNotifier extends AutoDisposeAsyncNotifier<List<StorefrontLocationDto>> {
  @override
  Future<List<StorefrontLocationDto>> build() async {
    final position = (await ref.watch(browsingLocationProvider.future)).position;
    return ref
        .read(storefrontRepositoryProvider)
        .listNearby(latitude: position?.latitude, longitude: position?.longitude);
  }
}

final nearbyStorefrontListProvider =
    AsyncNotifierProvider.autoDispose<NearbyStorefrontListNotifier, List<StorefrontLocationDto>>(
      NearbyStorefrontListNotifier.new,
    );
