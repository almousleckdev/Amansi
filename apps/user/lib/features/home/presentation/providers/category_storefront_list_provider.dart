import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/storefront_location_dto.dart';

final categoryStorefrontListProvider = FutureProvider.autoDispose.family<List<StorefrontLocationDto>, String>((
  ref,
  categoryId,
) async {
  final position = (await ref.watch(browsingLocationProvider.future)).position;
  return ref
      .read(storefrontRepositoryProvider)
      .listNearby(latitude: position?.latitude, longitude: position?.longitude, categoryId: categoryId);
});
