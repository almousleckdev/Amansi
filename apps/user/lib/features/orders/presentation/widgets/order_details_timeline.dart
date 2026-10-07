import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';

class OrderDetailsTimeline extends StatelessWidget {
  const OrderDetailsTimeline({super.key, required this.order});

  final OrderDto order;

  List<(String, DateTime)> _steps(AppLocalizations l10n) => [
    (l10n.orderDetailsPlaced, order.placedAt),
    if (order.paidAt != null) (l10n.orderDetailsPaid, order.paidAt!),
    if (order.acceptedAt != null) (l10n.orderDetailsAccepted, order.acceptedAt!),
    if (order.preparingAt != null) (l10n.orderDetailsPreparing, order.preparingAt!),
    if (order.readyAt != null) (l10n.orderDetailsReady, order.readyAt!),
    if (order.deliveredAt != null) (l10n.orderDetailsDelivered, order.deliveredAt!),
    if (order.rejectedAt != null) (l10n.orderDetailsRejected, order.rejectedAt!),
    if (order.cancelledAt != null) (l10n.orderDetailsCancelled, order.cancelledAt!),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    const style = TextStyle(fontSize: 13, color: AmansiColors.textMuted);
    return Column(
      children: [
        for (final (label, time) in _steps(l10n))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Expanded(child: Text(label, style: style)),
                Text(DateFormat.MMMd(localeName).add_Hm().format(time.toLocal()), style: style),
              ],
            ),
          ),
      ],
    );
  }
}
