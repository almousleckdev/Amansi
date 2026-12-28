import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../core/push/alert_presenter_provider.dart';
import '../../data/delivery_dto.dart';
import 'answered_offers_provider.dart';
import 'current_delivery_controller.dart';
import 'current_offer_provider.dart';
import 'presence_controller.dart';
import 'silenced_offers_provider.dart';

class DispatchActions {
  const DispatchActions(this._ref);

  final Ref _ref;

  void _answered(String offerId) {
    _ref.read(answeredOffersProvider).add(offerId);
    _ref.read(silencedOffersProvider).add(offerId);
    unawaited(_ref.read(alertPresenterProvider).stopRinging());
  }

  void _ringAgainIfUnheard(String offerId, ApiException error) {
    if (error.kind == ApiErrorKind.network) _ref.read(silencedOffersProvider).remove(offerId);
  }

  Future<DeliveryDto> acceptOffer(String offerId) async {
    _answered(offerId);
    try {
      final delivery = await _ref.read(dispatchRepositoryProvider).acceptOffer(offerId);
      _ref.invalidate(currentDeliveryProvider);
      _ref.invalidate(currentOfferProvider);
      await _ref.read(presenceProvider.notifier).refresh();
      return delivery;
    } on ApiException catch (error) {
      _ringAgainIfUnheard(offerId, error);
      _ref.invalidate(currentOfferProvider);
      rethrow;
    }
  }

  Future<void> declineOffer(String offerId) async {
    _answered(offerId);
    try {
      await _ref.read(dispatchRepositoryProvider).declineOffer(offerId);
    } on ApiException catch (error) {
      _ringAgainIfUnheard(offerId, error);
      rethrow;
    } finally {
      _ref.invalidate(currentOfferProvider);
    }
  }
}

final dispatchActionsProvider = Provider<DispatchActions>((ref) => DispatchActions(ref));
