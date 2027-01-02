import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/table_place.dart';
import '../../application/table_reception.dart';
import '../../data/seat_state.dart';
import '../../data/table_dto.dart';
import '../../data/table_seat.dart';
import '../providers/table_basket_provider.dart';
import '../providers/table_reception_provider.dart';
import '../reception_notes.dart';
import '../screens/table_menu_screen.dart';
import '../screens/table_order_screen.dart';
import '../show_table_visit.dart';
import 'join_table_dialog.dart';
import 'people_picker.dart';
import 'table_dialog.dart';

class TableWelcomeDialog extends ConsumerStatefulWidget {
  const TableWelcomeDialog({super.key, required this.code});

  final String code;

  @override
  ConsumerState<TableWelcomeDialog> createState() => _TableWelcomeDialogState();
}

class _TableWelcomeDialogState extends ConsumerState<TableWelcomeDialog> {
  static const _waitingHeight = 160.0;

  int _people = 2;

  void _openMenu(TableReception reception, {required int people}) {
    final navigator = Navigator.of(context);
    final place = TablePlace.scanned(widget.code, reception.table, people: people);
    unawaited(
      navigator.pushReplacement<void, bool>(
        MaterialPageRoute(builder: (_) => TableMenuScreen(place: place)),
        result: true,
      ),
    );
    if (reception.dishes.available.isEmpty) return;
    final basket = tableBasketProvider(place.basketKey);
    if (ref.read(basket).dishes.isEmpty) reception.dishes.available.forEach(ref.read(basket.notifier).add);
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => TableOrderScreen(place: place))));
  }

  Widget _welcomeBack(AppLocalizations l10n, TableDto table, String visitId) => TableDialog(
    table: table,
    title: table.location.businessDisplayName,
    messages: [l10n.tableAlreadyYours],
    actionLabel: l10n.tableSeeMyTable,
    onPressed: () => showTableVisit(context, visitId),
  );

  Widget _welcomeBooked(AppLocalizations l10n, TableReception reception) => TableDialog(
    table: reception.table,
    title: l10n.tableReadyTitle,
    messages: receptionNotes(l10n, reception),
    actionLabel: reception.dishes.available.isEmpty ? l10n.tableSeeMenu : l10n.tableSeeMyOrder,
    onPressed: () => _openMenu(reception, people: reception.arrival.booking?.partySize ?? _people),
  );

  Widget _welcome(AppLocalizations l10n, TableReception reception) => TableDialog(
    table: reception.table,
    title: l10n.tableWelcome(reception.table.location.businessDisplayName),
    messages: receptionNotes(l10n, reception),
    actionLabel: l10n.tableSeeMenu,
    onPressed: () => _openMenu(reception, people: _people),
    children: [
      Text(
        l10n.tableHowMany,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
      ),
      PeoplePicker(people: _people, onChanged: (people) => setState(() => _people = people)),
    ],
  );

  Widget _unknown(AppLocalizations l10n) => AmansiChoiceDialog(
    title: l10n.tableCodeUnknownTitle,
    placeholder: AmansiIcons.qrCode,
    detail: Text(
      l10n.tableCodeUnknownMessage,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AmansiColors.textMuted),
    ),
    footer: BottomActionBar(
      actionLabel: l10n.closeAction,
      loading: false,
      onPressed: () => Navigator.of(context).pop(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = tableReceptionProvider(widget.code);
    return ref
        .watch(provider)
        .when(
          loading: () => const SizedBox(
            height: _waitingHeight,
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
          error: (error, _) => switch (error) {
            ApiException(kind: ApiErrorKind.accountNotFound) => _unknown(l10n),
            _ => SingleChildScrollView(
              padding: const EdgeInsets.all(AmansiSpacing.l),
              child: ErrorRetryView(error: error, onRetry: () => ref.invalidate(provider)),
            ),
          },
          data: (reception) => switch (reception.seat) {
            TableSeat(:final visitId?) => _welcomeBack(l10n, reception.table, visitId),
            TableSeat(state: SeatState.inUse) => JoinTableDialog(code: widget.code, reception: reception),
            _ when reception.hasArrived => _welcomeBooked(l10n, reception),
            _ => _welcome(l10n, reception),
          },
        );
  }
}
