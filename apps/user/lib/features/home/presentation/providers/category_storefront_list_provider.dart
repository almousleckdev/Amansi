import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../data/storefront_location_dto.dart';

final categoryStorefrontListProvider =
    FutureProvider.autoDispose.family<List<StorefrontLocationDto>, String>((ref, categoryId) async {
  final address = await ref.watch(selectedAddressProvider.future);
  return ref.read(storefrontRepositoryProvider).listNearby(
        latitude: address?.latitude,
        longitude: address?.longitude,
        categoryId: categoryId,
      );
});
