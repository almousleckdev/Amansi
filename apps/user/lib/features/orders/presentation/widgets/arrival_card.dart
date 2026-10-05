import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_tracking.dart';
import '../formatting/arrival_window_label.dart';
import '../formatting/clock_label.dart';
import 'tracking_quick_action.dart';

class ArrivalCard extends StatelessWidget {
  const ArrivalCard({super.key, required this.tracking, required this.onCallRestaurant, required this.onContactRider});

  final OrderTracking tracking;
  final VoidCallback? onCallRestaurant;
  final VoidCallback? onContactRider;

  String _headline(AppLocalizations l10n, String localeName) {
    final order = tracking.order;
    final deliveredAt = order.deliveredAt;
    if (deliveredAt != null) return l10n.trackingDeliveredAt(clockLabel(deliveredAt, localeName));
    final arrival = tracking.delivery?.arrival;
    return arrival == null ? l10n.trackingNoEstimate : arrivalWindowLabel(arrival, localeName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final hasEstimate = tracking.delivery?.arrival != null || tracking.order.deliveredAt != null;
    return Container(
      decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingEstimatedArrival, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            _headline(l10n, localeName),
            style: TextStyle(fontSize: hasEstimate ? 26 : 14, fontWeight: FontWeight.w800, height: 1.2),
          ),
          const SizedBox(height: AmansiSpacing.s),
          const AmansiDivider(),
          Row(
            children: [
              Expanded(
                child: TrackingQuickAction(
                  icon: AmansiIcons.phone,
                  label: l10n.trackingCallRestaurant,
                  onTap: onCallRestaurant,
                ),
              ),
              Expanded(
                child: TrackingQuickAction(
                  icon: AmansiIcons.rider,
                  label: l10n.trackingContactRider,
                  onTap: onContactRider,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
