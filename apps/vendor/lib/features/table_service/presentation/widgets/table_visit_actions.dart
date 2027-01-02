import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/ask_in_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../orders/presentation/order_refusal.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../data/table_visit.dart';
import '../table_error_message.dart';
import 'collect_cash_sheet.dart';

class TableVisitActions extends ConsumerStatefulWidget {
  const TableVisitActions({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableVisitActions> createState() => _TableVisitActionsState();
}

class _TableVisitActionsState extends ConsumerState<TableVisitActions> with ApiActionRunner {
  Future<void> _free() async {
    final l10n = AppLocalizations.of(context);
    final number = widget.visit.tableNumber;
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.freeTableTitle(number),
      content: l10n.freeTableMessage,
      confirmText: l10n.freeTableAction,
      cancelText: l10n.cancelAction,
    );
    if (!sure || !mounted) return;
    final freed = await run(
      () => ref.read(orderBoardProvider.notifier).changeTable((tables) => tables.free(widget.visit.id)),
      describe: tableErrorMessage,
    );
    if (freed && mounted) _leave(l10n.tableFreedMessage(number));
  }

  Future<void> _closeUnpaid() async {
    final l10n = AppLocalizations.of(context);
    final visit = widget.visit;
    final board = ref.read(orderBoardProvider.notifier);
    final closed = await askInSheet(
      context,
      title: l10n.leftUnpaidTitle(visit.tableNumber),
      message: l10n.leftUnpaidMessage(visit.dueInCash.format(l10n.localeName)),
      hintText: l10n.reasonTitle,
      maxLength: OrderRefusal.maxReasonLength,
      submitLabel: l10n.leftUnpaidLabel,
      dismissLabel: l10n.cancelAction,
      doneMessage: l10n.tableFreedMessage(visit.tableNumber),
      describe: tableErrorMessage,
      send: (reason) => board.changeTable((tables) => tables.closeUnpaid(visit.id, reason)),
    );
    if (closed && mounted) Navigator.of(context).pop();
  }

  Future<void> _collectFromOne() async {
    final l10n = AppLocalizations.of(context);
    final strings = TableOrderStrings.of(context);
    final person = await showAmansiChoiceSheet<TablePerson>(
      context: context,
      title: l10n.collectFromOneAction,
      cancelLabel: l10n.cancelAction,
      choices: [
        for (final person in widget.visit.peopleWhoOwe)
          AmansiChoice(value: person, label: '${strings.nameOf(person)}, ${person.dueInCash.format(l10n.localeName)}'),
      ],
    );
    if (person != null && mounted) await CollectCashSheet.show(context, widget.visit, person: person);
  }

  void _leave(String message) {
    showAmansiMessage(context, message, tone: AmansiMessageTone.success);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    bool can(VendorPermission permission) => account?.can(permission) ?? false;
    final visit = widget.visit;
    final severalOwe = visit.peopleWhoOwe.length > 1;
    final buttons = [
      if (visit.owesCash && can(VendorPermission.cashCollect))
        ActionButton(
          label: severalOwe ? l10n.collectWholeTableAction : l10n.collectCashAction,
          onPressed: () => unawaited(CollectCashSheet.show(context, visit)),
        ),
      if (severalOwe && can(VendorPermission.cashCollect))
        ActionButton.secondary(label: l10n.collectFromOneAction, onPressed: () => unawaited(_collectFromOne())),
      if (visit.owesCash && !visit.hasOrderInProgress && can(VendorPermission.locationManage))
        ActionButton.secondary(label: l10n.leftUnpaidLabel, onPressed: _closeUnpaid),
      if (!visit.owesCash && !visit.hasOrderInProgress && can(VendorPermission.orderUpdate))
        ActionButton(label: l10n.freeTableAction, loading: busy, onPressed: _free),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return AmansiBottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s,
        children: buttons,
      ),
    );
  }
}
