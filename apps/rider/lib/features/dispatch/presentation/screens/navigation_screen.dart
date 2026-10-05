import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_pin.dart';
import '../../../../core/map/map_pin_kind.dart';
import '../../../../core/map/map_route_point.dart';
import '../../../../core/map/map_view_data.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../../core/platform/map_destination.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/delivery_dto.dart';
import '../providers/current_delivery_controller.dart';
import '../providers/presence_controller.dart';
import '../widgets/navigation_party_card.dart';
import '../widgets/navigation_start_pill.dart';

class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key});

  static const _headerHeight = 56.0;

  Future<void> _call(BuildContext context, WidgetRef ref, String? phoneNumber) async {
    if (phoneNumber == null) return;
    final opened = await ref.read(externalActionsProvider).call(phoneNumber);
    if (!opened && context.mounted) showAmansiMessage(context, AppLocalizations.of(context).callFailed);
  }

  MapViewData _mapData(DeliveryDto delivery, double? driverLatitude, double? driverLongitude) {
    final target = delivery.status.headsToCustomer ? delivery.dropoff : null;
    final targetLatitude = target?.latitude ?? delivery.pickup.latitude;
    final targetLongitude = target?.longitude ?? delivery.pickup.longitude;
    return MapViewData(
      centerLatitude: driverLatitude ?? targetLatitude,
      centerLongitude: driverLongitude ?? targetLongitude,
      pins: [
        if (target == null)
          MapPin(kind: MapPinKind.restaurant, latitude: delivery.pickup.latitude, longitude: delivery.pickup.longitude),
        if (target != null) MapPin(kind: MapPinKind.customer, latitude: target.latitude, longitude: target.longitude),
      ],
      route: [
        if (driverLatitude != null && driverLongitude != null)
          MapRoutePoint(latitude: driverLatitude, longitude: driverLongitude),
        MapRoutePoint(latitude: targetLatitude, longitude: targetLongitude),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final delivery = ref.watch(currentDeliveryProvider).valueOrNull;
    if (delivery == null) return const Scaffold(backgroundColor: AmansiColors.surfaceMuted);
    final position = ref.watch(presenceProvider).valueOrNull?.position;
    final toCustomer = delivery.status.headsToCustomer;
    final title = toCustomer ? l10n.enRouteToCustomerTitle : l10n.enRouteToRestaurantTitle;
    final (destinationLatitude, destinationLongitude) = toCustomer
        ? (delivery.dropoff.latitude, delivery.dropoff.longitude)
        : (delivery.pickup.latitude, delivery.pickup.longitude);
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Column(
          children: [
            ColoredBox(
              color: AmansiColors.primary,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: _headerHeight,
                  child: Row(
                    children: [
                      AmansiIconButton(
                        icon: AmansiIcons.close,
                        color: AmansiColors.surface,
                        tooltip: l10n.closeTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: AmansiColors.surface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ref.watch(driverMapBuilderProvider)(
                      _mapData(delivery, position?.latitude, position?.longitude),
                    ),
                  ),
                  Positioned(
                    left: AmansiSpacing.m,
                    bottom: AmansiSpacing.m,
                    child: NavigationStartPill(
                      onPressed: () => ref
                          .read(externalActionsProvider)
                          .openDirections(
                            MapDestination(latitude: destinationLatitude, longitude: destinationLongitude),
                          ),
                    ),
                  ),
                ],
              ),
            ),
            NavigationPartyCard(
              delivery: delivery,
              onCall: () =>
                  _call(context, ref, toCustomer ? delivery.dropoff.recipientPhone : delivery.pickup.phoneNumber),
            ),
          ],
        ),
      ),
    );
  }
}
