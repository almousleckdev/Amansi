import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/table_order_strings.dart';
import 'table_order.dart';
import 'table_order_status.dart';

class TableOrderStatusPill extends StatelessWidget {
  const TableOrderStatusPill({super.key, required this.order});

  final TableOrder order;

  AmansiStatusTone get _tone => switch (order.status) {
    TableOrderStatus.served => AmansiStatusTone.positive,
    TableOrderStatus.rejected || TableOrderStatus.cancelled => AmansiStatusTone.negative,
    TableOrderStatus.pendingPayment => AmansiStatusTone.warning,
    _ => AmansiStatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final strings = TableOrderStrings.of(context);
    return AmansiStatusPill(label: order.unanswered ? strings.unanswered : strings.status(order.status), tone: _tone);
  }
}
