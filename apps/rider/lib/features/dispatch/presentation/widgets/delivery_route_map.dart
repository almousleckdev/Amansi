import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_route_point.dart';
import '../../../../core/map/map_view_data.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';
import '../../data/position_dto.dart';

class DeliveryRouteMap extends ConsumerWidget {
  const DeliveryRouteMap({super.key, required this.delivery, required this.driverPosition, required this.onNavigate});

  static const height = 220.0;

  final DeliveryDto delivery;
  final PositionDto? driverPosition;
  final VoidCallback onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pickup = delivery.pickup;
    final dropoff = delivery.dropoff;
    final headsToCustomer = delivery.status.headsToCustomer;
    final targetLatitude = headsToCustomer ? dropoff.latitude : pickup.latitude;
    final targetLongitude = headsToCustomer ? dropoff.longitude : pickup.longitude;
    final from = driverPosition;
    final data = MapViewData(
      centerLatitude: from == null ? targetLatitude : (from.latitude + targetLatitude) / 2,
      centerLongitude: from == null ? targetLongitude : (from.longitude + targetLongitude) / 2,
      pins: [
        MapPin(kind: MapPinKind.restaurant, latitude: pickup.latitude, longitude: pickup.longitude),
        MapPin(kind: MapPinKind.customer, latitude: dropoff.latitude, longitude: dropoff.longitude),
      ],
      route: [
        if (from != null) MapRoutePoint(latitude: from.latitude, longitude: from.longitude),
        MapRoutePoint(latitude: targetLatitude, longitude: targetLongitude),
      ],
      interactive: false,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ref.watch(driverMapBuilderProvider)(data)),
            Positioned(
              right: AmansiSpacing.s,
              bottom: AmansiSpacing.s,
              child: AmansiCircleButton(
                icon: AmansiIcons.directions,
                tooltip: AppLocalizations.of(context).navigationAction,
                backgroundColor: AmansiColors.surface,
                iconColor: AmansiColors.primary,
                diameter: 44,
                onPressed: onNavigate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
