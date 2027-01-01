import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../orders/presentation/widgets/order_customer_line.dart';
import '../../data/table_ticket.dart';
import '../open_table_visit.dart';
import 'table_order_actions.dart';
import 'table_ticket_header.dart';

class TableTicketCard extends StatelessWidget {
  const TableTicketCard({super.key, required this.ticket, required this.showLocation});

  final TableTicket ticket;
  final bool showLocation;

  @override
  Widget build(BuildContext context) => AmansiSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmansiTappable(
          onTap: () => openTableVisit(context, ticket.visitId),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TickingBuilder(
                builder: (_, now) => TableTicketHeader(ticket: ticket, now: now, showLocation: showLocation),
              ),
              if (ticket.customer case final customer?) OrderCustomerLine(customer: customer),
              const AmansiDivider(spacing: AmansiSpacing.l),
              TableDishes(dishes: ticket.order.dishes, showPrices: false),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        TableOrderActions(tableNumber: ticket.tableNumber, order: ticket.order),
      ],
    ),
  );
}
