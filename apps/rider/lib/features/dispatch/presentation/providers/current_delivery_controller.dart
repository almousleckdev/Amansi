import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/delivery_dto.dart';
import 'day_summary_provider.dart';
import 'dispatch_timing.dart';
import 'presence_controller.dart';

class CurrentDeliveryController extends AutoDisposeAsyncNotifier<DeliveryDto?> {
  DeliveryDto? _completionUnanswered;

  @override
  Future<DeliveryDto?> build() async {
    final timer = Timer.periodic(DispatchTiming.deliveryRefresh, (_) => _refreshQuietly());
    ref.onDispose(timer.cancel);
    return _current();
  }

  Future<DeliveryDto?> _current() async =>
      await ref.read(dispatchRepositoryProvider).currentDelivery() ?? _completionUnanswered;

  Future<void> _refreshQuietly() async {
    if (state.valueOrNull == null) return;
    try {
      state = AsyncData(await _current());
    } on ApiException {
      return;
    }
  }

  Future<void> advance() async {
    final delivery = state.valueOrNull;
    if (delivery == null) return;
    await _refreshingOnConflict(() async {
      state = AsyncData(await ref.read(dispatchRepositoryProvider).advance(delivery.id, delivery.status));
    });
  }

  Future<DeliveryDto> complete(String code) =>
      _finish((deliveryId) => ref.read(dispatchRepositoryProvider).complete(deliveryId, code));

  Future<DeliveryDto> completeWithProof(String code, String photoPath) =>
      _finish((deliveryId) => ref.read(dispatchRepositoryProvider).completeWithProof(deliveryId, code, photoPath));

  Future<DeliveryDto> _finish(Future<DeliveryDto> Function(String deliveryId) send) async {
    final delivery = state.requireValue!;
    final completed = await _rememberingIfUnanswered(delivery, () => _refreshingOnConflict(() => send(delivery.id)));
    state = const AsyncData(null);
    ref.invalidate(daySummaryProvider);
    await ref.read(presenceProvider.notifier).refresh();
    return completed;
  }

  Future<DeliveryDto> _rememberingIfUnanswered(DeliveryDto delivery, Future<DeliveryDto> Function() finish) async {
    _completionUnanswered = null;
    try {
      return await finish();
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.network) _completionUnanswered = delivery;
      rethrow;
    }
  }

  Future<void> release(String reason) async {
    final delivery = state.requireValue!;
    await _refreshingOnConflict(() => ref.read(dispatchRepositoryProvider).release(delivery.id, reason));
    state = const AsyncData(null);
    await ref.read(presenceProvider.notifier).refresh();
  }

  Future<T> _refreshingOnConflict<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.conflict && error.code == 'DELIVERY_STATE_CONFLICT') {
        state = AsyncData(await _current());
      }
      rethrow;
    }
  }
}

final currentDeliveryProvider = AsyncNotifierProvider.autoDispose<CurrentDeliveryController, DeliveryDto?>(
  CurrentDeliveryController.new,
);
