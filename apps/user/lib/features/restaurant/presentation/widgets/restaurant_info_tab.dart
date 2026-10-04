import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/platform/external_actions.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/time/operating_time.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../home/data/storefront_status.dart';
import 'opening_hours_card.dart';
import 'restaurant_map_card.dart';

class RestaurantInfoTab extends ConsumerWidget {
  const RestaurantInfoTab({
    super.key,
    required this.location,
    this.mapBuilder = googleRestaurantMap,
    this.now,
  });

  final StorefrontLocationDto location;
  final RestaurantMapBuilder mapBuilder;
  final DateTime? now;

  MapDestination get _destination => MapDestination(latitude: location.latitude, longitude: location.longitude);

  Future<void> _reportIfFailed(BuildContext context, Future<bool> action) async {
    final opened = await action;
    if (!opened && context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).couldNotOpenMessage);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(externalActionsProvider);
    final isOpen = location.availability == 'OPEN';
    final distanceMeters = location.distanceMeters;
    void openDirections() => _reportIfFailed(context, actions.openDirections(_destination));
    void call() => _reportIfFailed(context, actions.call(location.phoneNumber));

    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.xl),
      child: Column(
        children: [
          AmansiSectionCard(
            title: l10n.infoDetailsTitle,
            child: Column(
              children: [
                AmansiDetailRow(
                  icon: AmansiIcons.place,
                  label: l10n.infoAddressLabel,
                  value: location.address,
                  onTap: openDirections,
                  trailing: AmansiIconButton(
                    icon: AmansiIcons.directions,
                    tooltip: l10n.infoDirectionsAction,
                    color: AmansiColors.primary,
                    onPressed: openDirections,
                  ),
                ),
                const AmansiDivider(),
                AmansiDetailRow(
                  icon: AmansiIcons.phone,
                  label: l10n.infoPhoneLabel,
                  value: localDigitsOf(location.phoneNumber),
                  onTap: call,
                  trailing: AmansiIconButton(
                    icon: AmansiIcons.phone,
                    tooltip: l10n.infoCallAction,
                    color: AmansiColors.primary,
                    onPressed: call,
                  ),
                ),
                const AmansiDivider(),
                AmansiDetailRow(
                  icon: AmansiIcons.time,
                  label: l10n.infoStatusLabel,
                  value: describeAvailability(
                    l10n,
                    availability: location.availability,
                    nextOpensAt: location.nextOpensAt,
                  ),
                  valueColor: isOpen ? AmansiColors.success : AmansiColors.danger,
                ),
                if (distanceMeters != null) ...[
                  const AmansiDivider(),
                  AmansiDetailRow(
                    icon: AmansiIcons.locationOn,
                    label: l10n.infoDistanceLabel,
                    value: '${(distanceMeters / 1000).toStringAsFixed(1)} km',
                  ),
                ],
                if (location.acceptsBookings) ...[
                  const AmansiDivider(),
                  AmansiDetailRow(
                    icon: AmansiIcons.calendar,
                    label: l10n.infoBookingsLabel,
                    value: l10n.infoBookingsAvailable,
                  ),
                ],
              ],
            ),
          ),
          if (location.openingHours.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.m),
            OpeningHoursCard(
              hours: location.openingHours,
              todayWeekday: operatingTime(now ?? DateTime.now()).weekday,
            ),
          ],
          const SizedBox(height: AmansiSpacing.m),
          AmansiSectionCard(
            title: l10n.infoLocationTitle,
            child: RestaurantMapCard(
              latitude: location.latitude,
              longitude: location.longitude,
              directionsLabel: l10n.infoDirectionsAction,
              onDirections: openDirections,
              mapBuilder: mapBuilder,
            ),
          ),
        ],
      ),
    );
  }
}
