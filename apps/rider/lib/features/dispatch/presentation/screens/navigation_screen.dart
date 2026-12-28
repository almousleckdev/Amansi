import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/map/map_route_point.dart';
import '../../../../core/providers/driver_map_builder_provider.dart';
import '../../../../core/providers/driver_position_provider.dart';
import '../../../../core/platform/map_destination.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/current_delivery_controller.dart';
import '../providers/presence_controller.dart';
import '../widgets/delivery_map_data_factory.dart';
import '../widgets/navigation_party_card.dart';
import '../widgets/navigation_start_pill.dart';

class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key});

  static const _headerHeight = 56.0;

  Future<void> _call(BuildContext context, WidgetRef ref, String? phoneNumber) async {
    if (phoneNumber == null) return;
    final opened = await ref.read(externalActionsProvider).call(phoneNumber);
    if (!opened && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).callFailed, tone: AmansiMessageTone.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final delivery = ref.watch(currentDeliveryProvider).valueOrNull;
    if (delivery == null) return const Scaffold(backgroundColor: AmansiColors.surface);
    final live = ref.watch(driverPositionProvider).valueOrNull;
    final reported = ref.watch(presenceProvider).valueOrNull?.position;
    final driver = live != null
        ? MapRoutePoint(latitude: live.latitude, longitude: live.longitude)
        : reported == null
        ? null
        : MapRoutePoint(latitude: reported.latitude, longitude: reported.longitude);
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
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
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
                      DeliveryMapDataFactory.build(delivery: delivery, driver: driver),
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
