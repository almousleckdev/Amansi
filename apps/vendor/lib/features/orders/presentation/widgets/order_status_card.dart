import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_moment.dart';
import '../formatting/order_status_label.dart';
import 'order_pills.dart';
import 'order_status_circle.dart';

class OrderStatusCard extends StatelessWidget {
  const OrderStatusCard({super.key, required this.order});

  static const _circleSize = 88.0;

  final VendorOrder order;

  bool get _saysMore => order.status.isOpen && order.status != OrderStatus.accepted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: TickingBuilder(
        builder: (_, now) => Row(
          children: [
            OrderStatusCircle(order: order, now: now, size: _circleSize),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderStatusLabel(l10n, order.status),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  if (_saysMore)
                    Text(
                      orderMoment(l10n, order, now),
                      style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                    ),
                  const SizedBox(height: AmansiSpacing.xs),
                  OrderPills(order: order, now: now),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
