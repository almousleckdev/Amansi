import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_order.dart';

class TablePaymentPill extends StatelessWidget {
  const TablePaymentPill({super.key, required this.order});

  final TableOrder order;

  @override
  Widget build(BuildContext context) => AmansiStatusPill(
    label: TableOrderStrings.of(context).payment(order.payment, paid: order.isPaid),
    tone: order.isPaid ? AmansiStatusTone.positive : AmansiStatusTone.warning,
  );
}
