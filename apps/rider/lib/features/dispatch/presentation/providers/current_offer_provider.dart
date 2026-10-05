import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/offer_dto.dart';
import 'dispatch_timing.dart';
import 'presence_controller.dart';

final currentOfferProvider = StreamProvider.autoDispose<OfferDto?>((ref) {
  final repository = ref.watch(dispatchRepositoryProvider);
  final listening = ref.watch(
    presenceProvider.select((presence) => presence.valueOrNull?.isAvailableForOffers ?? false),
  );
  final controller = StreamController<OfferDto?>();
  if (!listening) {
    controller.add(null);
    ref.onDispose(controller.close);
    return controller.stream;
  }
  Future<void> poll() async {
    try {
      final offer = await repository.currentOffer();
      if (!controller.isClosed) controller.add(offer);
    } on ApiException catch (error) {
      if (!controller.isClosed) controller.addError(error);
    }
  }

  poll();
  final timer = Timer.periodic(DispatchTiming.offerPollInterval, (_) => poll());
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});
