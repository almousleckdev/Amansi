import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../rider_tracking/presentation/order_rider_row.dart';
import '../../data/order_status.dart';
import '../../../../core/widgets/highlighted_note.dart';
import '../../data/vendor_order.dart';
import '../open_order_details.dart';
import 'message_customer_button.dart';
import 'order_actions.dart';
import 'order_customer_line.dart';
import 'order_line_row.dart';
import 'order_ticket_header.dart';

class OrderTicket extends StatelessWidget {
  const OrderTicket({super.key, required this.order, required this.showLocation});

  final VendorOrder order;
  final bool showLocation;

  bool get _isReady => order.status == OrderStatus.readyForPickup;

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
                if (order.customer case final customer?)
                  OrderCustomerLine(
                    customer: customer,
                    action: _isReady ? MessageCustomerButton(orderId: order.id) : null,
                  ),
                if (!_isReady) ...[
                  const AmansiDivider(spacing: AmansiSpacing.l),
                  for (final line in order.lines) OrderLineRow(line: line),
                ],
                if (order.note case final note?) HighlightedNote(note: note),
              ],
            ),
          ),
          if (_isReady) ...[
            const AmansiDivider(spacing: AmansiSpacing.l),
            OrderRiderRow(orderId: order.id, code: order.shortCode),
          ] else ...[
            const SizedBox(height: AmansiSpacing.m),
            OrderActions(order: order),
          ],
        ],
      ),
    );
  }
}
