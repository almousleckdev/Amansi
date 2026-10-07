import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_permission_status.dart';
import '../../../../core/providers/location_service_provider.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/presence_dto.dart';
import 'go_online_outcome.dart';

class PresenceController extends AutoDisposeAsyncNotifier<PresenceDto> {
  @override
  Future<PresenceDto> build() => ref.read(dispatchRepositoryProvider).presence();

  Future<GoOnlineOutcome> goOnline() async {
    final location = ref.read(locationServiceProvider);
    if (!await location.isLocationServiceEnabled()) return GoOnlineOutcome.locationServiceOff;
    var permission = await location.checkPermission();
    if (permission != LocationPermissionStatus.granted) permission = await location.requestPermission();
    switch (permission) {
      case LocationPermissionStatus.granted:
        break;
      case LocationPermissionStatus.deniedForever:
        return GoOnlineOutcome.permissionBlocked;
      case LocationPermissionStatus.denied:
      case LocationPermissionStatus.notRequested:
        return GoOnlineOutcome.permissionDenied;
    }
    final position = await location.currentPosition();
    final presence = await ref
        .read(dispatchRepositoryProvider)
        .goOnline(latitude: position.latitude, longitude: position.longitude);
    state = AsyncData(presence);
    return GoOnlineOutcome.online;
  }

  Future<void> goOffline() async {
    state = AsyncData(await ref.read(dispatchRepositoryProvider).goOffline());
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(dispatchRepositoryProvider).presence());
  }
}

final presenceProvider = AsyncNotifierProvider.autoDispose<PresenceController, PresenceDto>(PresenceController.new);
