import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/leg_dto.dart';
import 'order_status_tag.dart';
import 'order_tag_tone.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.reference,
    required this.statusLabel,
    required this.tone,
    required this.restaurantName,
    required this.leg,
    required this.earning,
    this.time,
    this.onTap,
  });

  final String reference;
  final String statusLabel;
  final OrderTagTone tone;
  final String restaurantName;
  final LegDto leg;
  final MoneyDto earning;
  final DateTime? time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final moment = time;
    final localTime = moment == null
        ? null
        : MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(TimeOfDay.fromDateTime(moment.toLocal()), alwaysUse24HourFormat: true);
    return AmansiTappable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.activeDeliveryReference(reference),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                OrderStatusTag(label: statusLabel, tone: tone),
              ],
            ),
            const SizedBox(height: AmansiSpacing.s),
            Row(
              children: [
                const AmansiIcon(AmansiIcons.restaurant, size: 18, color: AmansiColors.primary),
                const SizedBox(width: AmansiSpacing.s),
                Expanded(
                  child: Text(
                    restaurantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: AmansiColors.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.xs),
            Row(
              children: [
                const AmansiIcon(AmansiIcons.place, size: 18, color: AmansiColors.primary),
                const SizedBox(width: AmansiSpacing.s),
                Flexible(
                  child: Text(
                    l10n.distanceAndMinutes(formatKilometers(leg.kilometers, localeName), leg.minutes),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.s),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    earning.formatWithCode(localeName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                if (localTime != null)
                  Text(localTime, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
