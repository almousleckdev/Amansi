import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_route_point.dart';
import '../../../../core/map/map_view_data.dart';
import '../../../../core/providers/current_device_location_provider.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../../core/providers/driver_position_provider.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/data/presence_dto.dart';

class HomeMap extends ConsumerWidget {
  const HomeMap({super.key, required this.presence, required this.offer});

  static const _defaultLatitude = 12.6392;
  static const _defaultLongitude = -8.0029;

  final PresenceDto presence;
  final OfferDto? offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driver = presence.isOnline ? _driverPosition(ref) : null;
    final pickup = offer?.pickup;
    final deviceLocation = ref.watch(currentDeviceLocationProvider).valueOrNull;
    final data = MapViewData(
      centerLatitude: driver?.latitude ?? pickup?.latitude ?? deviceLocation?.latitude ?? _defaultLatitude,
      centerLongitude: driver?.longitude ?? pickup?.longitude ?? deviceLocation?.longitude ?? _defaultLongitude,
      driver: driver,
      pins: [
        if (pickup != null) MapPin(kind: MapPinKind.restaurant, latitude: pickup.latitude, longitude: pickup.longitude),
      ],
    );
    return ref.watch(driverMapBuilderProvider)(data);
  }

  MapRoutePoint? _driverPosition(WidgetRef ref) {
    final live = ref.watch(driverPositionProvider).valueOrNull;
    if (live != null) return MapRoutePoint(latitude: live.latitude, longitude: live.longitude);
    final reported = presence.position;
    if (reported == null) return null;
    return MapRoutePoint(latitude: reported.latitude, longitude: reported.longitude);
  }
}
