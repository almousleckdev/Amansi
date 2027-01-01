import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import '../../data/campaign_dto.dart';

final nearbyCampaignsProvider = FutureProvider.autoDispose<List<CampaignDto>>((ref) async {
  final position = (await ref.watch(browsingLocationProvider.future)).position;
  if (position == null) return const [];
  return ref.watch(promotionsRepositoryProvider).campaigns(latitude: position.latitude, longitude: position.longitude);
});
