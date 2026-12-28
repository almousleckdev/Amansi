import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'answered_offers_provider.dart';
import 'current_offer_provider.dart';
import 'presence_controller.dart';

class MissedOfferController extends AutoDisposeNotifier<String?> {
  @override
  String? build() {
    ref.listen(currentOfferProvider, (previous, next) {
      final offerId = previous?.valueOrNull?.id;
      if (offerId == null || !next.hasValue || next.valueOrNull?.id == offerId) return;
      if (ref.read(answeredOffersProvider).contains(offerId)) return;
      final available = ref.read(presenceProvider).valueOrNull?.isAvailableForOffers ?? false;
      if (available) state = offerId;
    });
    return null;
  }

  void announced() => state = null;
}

final missedOfferProvider = NotifierProvider.autoDispose<MissedOfferController, String?>(MissedOfferController.new);
