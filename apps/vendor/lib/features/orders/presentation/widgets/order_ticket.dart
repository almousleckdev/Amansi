import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../data/order_status.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../data/vendor_order.dart';
import '../open_order_details.dart';
import 'order_actions.dart';
import 'order_handover.dart';
import 'order_line_row.dart';
import 'order_ticket_header.dart';

class OrderTicket extends StatelessWidget {
  const OrderTicket({super.key, required this.order, required this.showLocation});

  final VendorOrder order;
  final bool showLocation;

  @override
  Widget build(BuildContext context) {
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiTappable(
            onTap: () => openOrderDetails(context, order),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TickingBuilder(
                  builder: (_, now) => OrderTicketHeader(order: order, now: now, showLocation: showLocation),
                ),
                const AmansiDivider(spacing: AmansiSpacing.l),
                for (final line in order.lines) OrderLineRow(line: line),
                if (order.note case final note?) HighlightedNote(note: note),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          if (order.status == OrderStatus.readyForPickup)
            OrderHandover(code: order.shortCode)
          else
            OrderActions(order: order),
        ],
      ),
    );
  }
}
