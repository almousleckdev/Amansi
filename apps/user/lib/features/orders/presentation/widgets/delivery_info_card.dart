import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import 'delivery_info_row.dart';

class DeliveryInfoCard extends StatelessWidget {
  const DeliveryInfoCard({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final recipient = [order.delivery.recipientName, order.delivery.recipientPhone].whereType<String>().join(' · ');
    final note = order.delivery.note;
    final reason = order.statusReason;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.trackingDeliveryInfoTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.s),
          DeliveryInfoRow(label: l10n.trackingAddressLabel, value: order.delivery.fullAddress),
          if (recipient.isNotEmpty) DeliveryInfoRow(label: l10n.trackingRecipientLabel, value: recipient),
          if (note != null && note.isNotEmpty) DeliveryInfoRow(label: l10n.trackingNoteLabel, value: note),
          DeliveryInfoRow(label: l10n.trackingReferenceLabel, value: order.reference),
          DeliveryInfoRow(
            label: l10n.trackingPlacedAtLabel,
            value:
                '${order.placedAt.toLocal().day}/${order.placedAt.toLocal().month} ${clockLabel(order.placedAt, localeName)}',
          ),
          if (reason != null && reason.isNotEmpty)
            DeliveryInfoRow(label: l10n.trackingNoteLabel, value: l10n.trackingStatusReason(reason)),
        ],
      ),
    );
  }
}
