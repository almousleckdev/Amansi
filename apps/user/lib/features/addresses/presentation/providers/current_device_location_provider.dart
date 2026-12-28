import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/lat_lng.dart';
import '../../data/location_permission_status.dart';
import '../../data/location_unavailable.dart';

class CurrentDeviceLocationNotifier extends AutoDisposeAsyncNotifier<LatLng?> {
  static const _minimumMoveMeters = 100.0;
  static const _retryInterval = Duration(seconds: 15);

  @override
  Future<LatLng?> build() async {
    try {
      return await _locate(askForPermission: true);
    } catch (_) {
      final retry = Timer.periodic(_retryInterval, (timer) async {
        await refresh();
        if (!state.hasError) timer.cancel();
      });
      ref.onDispose(retry.cancel);
      throw const LocationUnavailable();
    }
  }

  Future<void> refresh() async {
    final link = ref.keepAlive();
    try {
      if (state.isLoading) return;
      final latest = await _locate(askForPermission: false);
      if (state.hasError || _hasMoved(state.valueOrNull, latest)) state = AsyncData(latest);
    } catch (_) {
      return;
    } finally {
      link.close();
    }
  }

  Future<LatLng?> _locate({required bool askForPermission}) async {
    final locationService = ref.read(locationServiceProvider);
    if (!await locationService.isLocationServiceEnabled()) return null;
    var permission = await locationService.checkPermission();
    if (askForPermission &&
        (permission == LocationPermissionStatus.notRequested || permission == LocationPermissionStatus.denied)) {
      permission = await locationService.requestPermission();
    }
    if (permission != LocationPermissionStatus.granted) return null;
    return locationService.currentPosition();
  }

  static bool _hasMoved(LatLng? known, LatLng? latest) {
    if (known == null || latest == null) return known != latest;
    return known.metersTo(latest) >= _minimumMoveMeters;
  }
}

final currentDeviceLocationProvider = AsyncNotifierProvider.autoDispose<CurrentDeviceLocationNotifier, LatLng?>(
  CurrentDeviceLocationNotifier.new,
);
