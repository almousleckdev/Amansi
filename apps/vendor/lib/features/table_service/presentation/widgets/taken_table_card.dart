import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/room_table_state.dart';
import '../../data/table_visit.dart';
import 'room_state_tag.dart';
import 'waiter_call_panel.dart';

class TakenTableCard extends StatelessWidget {
  const TakenTableCard({super.key, required this.visit, required this.onOpen});

  final TableVisit visit;
  final VoidCallback onOpen;

  String? _amount(AppLocalizations l10n) => switch (visit.state) {
    RoomTableState.toConfirm => visit.toConfirm.format(l10n.localeName),
    _ when visit.owesCash => l10n.stillToCollect(visit.dueInCash.format(l10n.localeName)),
    _ => null,
  };

  String? _names(BuildContext context) {
    final present = visit.people.where((person) => person.isPresent);
    return present.isEmpty ? null : present.map(TableOrderStrings.of(context).nameOf).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = _amount(l10n);
    return Semantics(
      button: true,
      child: AmansiTappable(
        onTap: onOpen,
        child: TablePlaceCard(
          number: visit.tableNumber,
          title: TableOrderStrings.of(context).table(visit.tableNumber),
          detail: [
            _names(context) ?? visit.customer?.name ?? l10n.unknownCustomer,
            l10n.visitSummary(BookingStrings.of(context).guests(visit.partySize), formatOperatingTime(visit.openedAt)),
          ].join('\n'),
          trailing: const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AmansiSpacing.m,
            children: [
              if (visit.openCall case final call?) WaiterCallPanel(visitId: visit.id, call: call),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AmansiSpacing.s,
                runSpacing: AmansiSpacing.s,
                children: [
                  RoomStateTag(state: visit.state),
                  if (amount != null) Text(amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
