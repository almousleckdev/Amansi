import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/offer.dart';
import '../../data/offer_kind.dart';
import 'offer_list_controller.dart';

final offerListProviders = {
  for (final kind in OfferKind.values)
    kind: AsyncNotifierProvider.autoDispose<OfferListController, PagedList<Offer>>(() => OfferListController(kind)),
};
