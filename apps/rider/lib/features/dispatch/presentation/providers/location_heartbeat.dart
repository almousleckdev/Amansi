import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/geo_position.dart';
import '../../../../core/location/location_permission_status.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/driver_availability.dart';
import 'dispatch_timing.dart';
import 'presence_controller.dart';

class LocationHeartbeat extends AutoDisposeNotifier<void> {
  Timer? _timer;
  Timer? _movementCooldown;
  StreamSubscription<GeoPosition>? _movements;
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
    if (availability == DriverAvailability.onDelivery) {
      _movements = ref.read(locationServiceProvider).positionStream().listen(_onMovement);
    }
    _report();
  }

  void _onMovement(GeoPosition position) {
    if (_movementCooldown?.isActive ?? false) return;
    _movementCooldown = Timer(DispatchTiming.movementReportCooldown, () {});
    _send(position);
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _movementCooldown?.cancel();
    _movementCooldown = null;
    _movements?.cancel();
    _movements = null;
    _scheduledFor = null;
  }

  Future<bool> _hasLocationAccess() async {
    final location = ref.read(locationServiceProvider);
    var permission = await location.checkPermission();
    if (permission != LocationPermissionStatus.granted) permission = await location.requestPermission();
    return permission == LocationPermissionStatus.granted;
  }

  Future<void> _send(GeoPosition position) async {
    try {
      await ref
          .read(dispatchRepositoryProvider)
          .reportLocation(latitude: position.latitude, longitude: position.longitude);
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.conflict) await ref.read(presenceProvider.notifier).refresh();
    } on Object {
      return;
    }
  }

  Future<void> _report() async {
    try {
      if (!await _hasLocationAccess()) {
        await ref.read(presenceProvider.notifier).goOffline();
        return;
      }
      await _send(await ref.read(locationServiceProvider).currentPosition());
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.conflict) await ref.read(presenceProvider.notifier).refresh();
    } on Object {
      return;
    }
  }
}

final locationHeartbeatProvider = NotifierProvider.autoDispose<LocationHeartbeat, void>(LocationHeartbeat.new);
