import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/nearby_promotions_dto.dart';

final nearbyPromotionsProvider = FutureProvider.autoDispose<NearbyPromotionsDto>((ref) async {
  final position = (await ref.watch(browsingLocationProvider.future)).position;
  if (position == null) return NearbyPromotionsDto.none;
  return ref.watch(promotionsRepositoryProvider).nearby(latitude: position.latitude, longitude: position.longitude);
});
