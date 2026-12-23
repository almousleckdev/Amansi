import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/current_device_location_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/storefront_location_dto.dart';

final categoryStorefrontListProvider = FutureProvider.autoDispose.family<List<StorefrontLocationDto>, String>((
  ref,
  categoryId,
) async {
  final address = await ref.watch(selectedAddressProvider.future);
  var latitude = address?.latitude;
  var longitude = address?.longitude;
  if (latitude == null || longitude == null) {
    final current = await ref.watch(currentDeviceLocationProvider.future);
    latitude = current?.latitude;
    longitude = current?.longitude;
  }
  return ref
      .read(storefrontRepositoryProvider)
      .listNearby(latitude: latitude, longitude: longitude, categoryId: categoryId);
});
