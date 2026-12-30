import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/history_entry_dto.dart';
import 'delivery_detail_row.dart';

class HistoryEntryDetailsSheet extends StatelessWidget {
  const HistoryEntryDetailsSheet({super.key, required this.entry});

  final HistoryEntryDto entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final time = DateFormat.yMMMd(localeName).add_Hm();
    final reason = entry.releaseReason;
    final ended = entry.endedAt;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.deliveryDetailsTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.xs),
            Text(
              l10n.activeDeliveryReference(entry.orderReference),
              style: const TextStyle(fontSize: 13, color: AmansiColors.primary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.s),
            const AmansiDivider(),
            const SizedBox(height: AmansiSpacing.xs),
            DeliveryDetailRow(label: l10n.deliveryDetailsRestaurant, value: entry.pickupName),
            DeliveryDetailRow(label: l10n.deliveryDetailsDropoff, value: entry.dropoffLandmark),
            DeliveryDetailRow(label: l10n.deliveryDetailsItems, value: l10n.itemsCount(entry.itemCount)),
            DeliveryDetailRow(
              label: l10n.deliveryDetailsDistance,
              value: l10n.distanceAndMinutes(
                formatKilometers(entry.delivery.kilometers, localeName),
                entry.delivery.minutes,
              ),
            ),
            DeliveryDetailRow(
              label: l10n.deliveryDetailsEarning,
              value: entry.driverEarning.formatWithCode(localeName),
            ),
            DeliveryDetailRow(label: l10n.deliveryDetailsAccepted, value: time.format(entry.assignedAt.toLocal())),
            if (ended != null) DeliveryDetailRow(label: l10n.deliveryDetailsEnded, value: time.format(ended.toLocal())),
            if (reason != null) DeliveryDetailRow(label: l10n.deliveryDetailsReason, value: reason),
          ],
        ),
      ),
    );
  }
}
