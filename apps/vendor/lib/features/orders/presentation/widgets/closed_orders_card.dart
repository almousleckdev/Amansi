import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../data/vendor_order.dart';
import 'closed_order_row.dart';

class ClosedOrdersCard extends StatelessWidget {
  const ClosedOrdersCard({super.key, required this.orders, required this.subtitleOf, this.title});

  final String? title;
  final List<VendorOrder> orders;
  final String Function(VendorOrder order) subtitleOf;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    title: title,
    child: Column(
      children: [
        for (final (index, order) in orders.indexed) ...[
          if (index > 0) const AmansiDivider(),
          ClosedOrderRow(order: order, subtitle: subtitleOf(order)),
        ],
      ],
    ),
  );
}
