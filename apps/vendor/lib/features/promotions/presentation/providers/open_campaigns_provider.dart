import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/offer.dart';
import '../../data/offer_kind.dart';
import '../../data/offer_status.dart';

const _most = 50;

final openCampaignsProvider = FutureProvider.autoDispose<List<Offer>>((ref) async {
  final page = await ref
      .watch(offerRepositoryProvider)
      .list(OfferKind.campaign, page: 0, size: _most, status: OfferStatus.active);
  return page.items;
});
