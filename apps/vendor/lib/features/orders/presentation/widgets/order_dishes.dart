import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/highlighted_note.dart';
import '../../data/vendor_order.dart';
import 'order_line_row.dart';
import 'order_total_row.dart';

class OrderDishes extends StatelessWidget {
  const OrderDishes({super.key, required this.order, this.showImages = false});

  final VendorOrder order;
  final bool showImages;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final line in order.lines) OrderLineRow(line: line, showPrice: true, showImage: showImages),
      if (order.note case final note?) HighlightedNote(note: note),
      const AmansiDivider(spacing: AmansiSpacing.l),
      OrderTotalRow(order: order),
    ],
  );
}
