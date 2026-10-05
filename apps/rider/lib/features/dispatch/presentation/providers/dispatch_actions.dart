import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/delivery_dto.dart';
import 'current_delivery_controller.dart';
import 'current_offer_provider.dart';
import 'presence_controller.dart';

class DispatchActions {
  const DispatchActions(this._ref);

  final Ref _ref;

  Future<DeliveryDto> acceptOffer(String offerId) async {
    try {
      final delivery = await _ref.read(dispatchRepositoryProvider).acceptOffer(offerId);
      _ref.invalidate(currentDeliveryProvider);
      _ref.invalidate(currentOfferProvider);
      await _ref.read(presenceProvider.notifier).refresh();
      return delivery;
    } on ApiException {
      _ref.invalidate(currentOfferProvider);
      rethrow;
    }
  }

  Future<void> declineOffer(String offerId) async {
    try {
      await _ref.read(dispatchRepositoryProvider).declineOffer(offerId);
    } finally {
      _ref.invalidate(currentOfferProvider);
    }
  }
}

final dispatchActionsProvider = Provider<DispatchActions>((ref) => DispatchActions(ref));
