import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/driver_availability.dart';
import 'dispatch_timing.dart';
import 'presence_controller.dart';

class LocationHeartbeat extends AutoDisposeNotifier<void> {
  Timer? _timer;
  DriverAvailability? _scheduledFor;

  @override
  void build() {
    ref.onDispose(_stop);
    ref.listen(presenceProvider, (_, next) => _schedule(next.valueOrNull?.availability), fireImmediately: true);
  }

  void _schedule(DriverAvailability? availability) {
    if (availability == _scheduledFor) return;
    _stop();
    _scheduledFor = availability;
    if (availability == null || !availability.isOnline) return;
    final interval = availability == DriverAvailability.onDelivery
        ? DispatchTiming.deliveryHeartbeat
        : DispatchTiming.idleHeartbeat;
    _timer = Timer.periodic(interval, (_) => _report());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _scheduledFor = null;
  }

  Future<void> _report() async {
    try {
      final position = await ref.read(locationServiceProvider).currentPosition();
      await ref
          .read(dispatchRepositoryProvider)
          .reportLocation(latitude: position.latitude, longitude: position.longitude);
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.conflict) await ref.read(presenceProvider.notifier).refresh();
    } on Object {
      return;
    }
  }
}

final locationHeartbeatProvider = NotifierProvider.autoDispose<LocationHeartbeat, void>(LocationHeartbeat.new);
