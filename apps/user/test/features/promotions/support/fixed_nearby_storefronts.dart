import 'package:user_app/features/home/data/storefront_location_dto.dart';
import 'package:user_app/features/home/presentation/providers/nearby_storefront_list_provider.dart';

class FixedNearbyStorefronts extends NearbyStorefrontListNotifier {
  FixedNearbyStorefronts(this.locations);

  final List<StorefrontLocationDto> locations;

  @override
  Future<List<StorefrontLocationDto>> build() async => locations;
}
