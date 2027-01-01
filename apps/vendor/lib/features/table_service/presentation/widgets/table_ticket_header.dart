import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_stage.dart';
import '../../../orders/presentation/formatting/order_timing.dart';
import '../../../orders/presentation/widgets/timing_circle.dart';
import '../../data/table_ticket.dart';

class TableTicketHeader extends StatelessWidget {
  const TableTicketHeader({super.key, required this.ticket, required this.now, required this.showLocation});

  static const _muted = TextStyle(fontSize: 13, color: AmansiColors.textMuted);

  final TableTicket ticket;
  final DateTime now;
  final bool showLocation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = TableOrderStrings.of(context);
    final order = ticket.order;
    final waiting = ticket.stage == OrderStage.waiting;
    final timing = waiting ? OrderTiming.toAnswer(ticket, now) : null;
    final minutes = now.difference(ticket.receivedAt).inMinutes;
    return Row(
      children: [
        if (timing == null)
          const AmansiIconBadge(icon: AmansiIcons.table, size: AmansiTimerCircle.defaultSize)
        else
          TimingCircle(timing: timing, caption: l10n.timeLeftCaption),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.table(ticket.tableNumber),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Text(minutes < 1 ? l10n.receivedNow : l10n.receivedAgo(minutes), style: _muted),
              if (showLocation) Text(ticket.locationName, style: _muted),
              const SizedBox(height: AmansiSpacing.xs),
              TablePaymentPill(order: order),
            ],
          ),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Text(order.total.format(l10n.localeName), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
