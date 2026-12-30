import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_tracking.dart';
import '../formatting/arrival_window_label.dart';
import 'tracking_quick_action.dart';

class ArrivalCard extends StatelessWidget {
  const ArrivalCard({
    super.key,
    required this.tracking,
    required this.onEditAddress,
    required this.onExpedite,
    required this.onCallRestaurant,
    required this.onContactRider,
    this.riderUnread = 0,
  });

  final OrderTracking tracking;
  final VoidCallback? onEditAddress;
  final VoidCallback? onExpedite;
  final VoidCallback? onCallRestaurant;
  final VoidCallback? onContactRider;
  final int riderUnread;

  String _headline(AppLocalizations l10n, String localeName) {
    final order = tracking.order;
    final deliveredAt = order.deliveredAt;
    if (deliveredAt != null) return l10n.trackingDeliveredAt(clockLabel(deliveredAt, localeName));
    final arrival = tracking.arrival;
    return arrival == null ? l10n.trackingNoEstimate : arrivalWindowLabel(arrival, localeName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final hasEstimate = tracking.arrival != null || tracking.order.deliveredAt != null;
    return Container(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingEstimatedArrival, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            _headline(l10n, localeName),
            style: TextStyle(fontSize: hasEstimate ? 26 : 14, fontWeight: FontWeight.w600, height: 1.2),
          ),
          const SizedBox(height: AmansiSpacing.s),
          const AmansiDivider(),
          Row(
            children: [
              Expanded(
                child: TrackingQuickAction(
                  icon: AmansiIcons.edit,
                  label: l10n.trackingEditAddress,
                  onTap: onEditAddress,
                ),
              ),
              Expanded(
                child: TrackingQuickAction(icon: AmansiIcons.speed, label: l10n.trackingExpedite, onTap: onExpedite),
              ),
              Expanded(
                child: TrackingQuickAction(
                  icon: AmansiIcons.phone,
                  label: l10n.trackingCallRestaurant,
                  onTap: onCallRestaurant,
                ),
              ),
              Expanded(
                child: TrackingQuickAction(
                  icon: AmansiIcons.chat,
                  label: l10n.trackingChatRider,
                  onTap: onContactRider,
                  unreadCount: riderUnread,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
