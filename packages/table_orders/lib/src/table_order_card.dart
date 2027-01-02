import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_dishes.dart';
import 'table_order.dart';
import 'table_order_status_pill.dart';
import 'table_payment_pill.dart';

class TableOrderCard extends StatelessWidget {
  const TableOrderCard({super.key, required this.order, this.orderedBy, this.actions});

  static const _title = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

  final TableOrder order;
  final String? orderedBy;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final strings = TableOrderStrings.of(context);
    final actions = this.actions;
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AmansiSpacing.s,
            runSpacing: AmansiSpacing.xs,
            children: [
              Text(strings.orderAt(formatOperatingTime(order.receivedAt)), style: _title),
              TableOrderStatusPill(order: order),
            ],
          ),
          if (orderedBy case final name?)
            Text(name, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          const SizedBox(height: AmansiSpacing.s),
          TableDishes(dishes: order.dishes),
          const AmansiDivider(spacing: AmansiSpacing.m),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AmansiSpacing.s,
            runSpacing: AmansiSpacing.xs,
            children: [
              if (order.status.isClosedWithoutMeal) const SizedBox.shrink() else TablePaymentPill(order: order),
              Text(order.total.format(strings.languageCode), style: _title),
            ],
          ),
          if (order.reason case final reason?) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(reason, style: const TextStyle(fontSize: 14)),
          ],
          if (order.refundable) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Text(strings.refunded, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
          ],
          if (actions != null) ...[const SizedBox(height: AmansiSpacing.m), actions],
        ],
      ),
    );
  }
}
