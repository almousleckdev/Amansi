import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_moment.dart';
import 'order_pills.dart';
import 'order_status_circle.dart';

class OrderTicketHeader extends StatelessWidget {
  const OrderTicketHeader({super.key, required this.order, required this.now, required this.showLocation});

  static const _muted = TextStyle(fontSize: 13, color: AmansiColors.textMuted);

  final VendorOrder order;
  final DateTime now;
  final bool showLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        OrderStatusCircle(order: order, now: now),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.shortCode, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              Text(orderMoment(l10n, order, now), style: _muted),
              if (showLocation) Text(order.locationName, style: _muted),
              OrderPills(order: order, now: now),
            ],
          ),
        ),
        if (order.status == OrderStatus.readyForPickup) ...[
          const SizedBox(width: AmansiSpacing.s),
          AmansiStatusPill(label: l10n.dishCount(order.dishCount), tone: AmansiStatusTone.neutral),
        ],
        if (order.status == OrderStatus.placed) ...[
          const SizedBox(width: AmansiSpacing.s),
          Text(
            order.subtotal.format(l10n.localeName),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ],
      ],
    );
  }
}
