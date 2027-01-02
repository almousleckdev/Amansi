import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../pay_table_bill.dart';
import '../providers/table_visit_provider.dart';
import '../table_error_message.dart';
import '../widgets/table_payment_choice.dart';
import '../widgets/visited_place_card.dart';

class TableBillScreen extends ConsumerStatefulWidget {
  const TableBillScreen({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<TableBillScreen> createState() => _TableBillScreenState();
}

class _TableBillScreenState extends ConsumerState<TableBillScreen> {
  static const _changedCodes = {'TOTAL_CHANGED', 'TABLE_NOTHING_DUE', 'TABLE_ORDER_IN_PROGRESS', 'TABLE_VISIT_CLOSED'};

  TablePayment _payment = TablePayment.app;
  bool _sending = false;

  Future<bool> _settle() async {
    if (_payment == TablePayment.app) return payTableBill(context, widget.visit);
    await ref.read(tableVisitRepositoryProvider).askToPayInCash(widget.visit.id);
    return true;
  }

  Future<void> _pay() async {
    setState(() => _sending = true);
    try {
      if (await _settle() && mounted) Navigator.of(context).pop();
    } on ApiException catch (failure) {
      if (!mounted) return;
      showAmansiMessage(context, tableErrorMessage(context, failure), tone: AmansiMessageTone.error);
      if (_changedCodes.contains(failure.code)) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _sending = false);
      ref.invalidate(tableVisitProvider(widget.visit.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visit = widget.visit;
    final due = visit.dueInCash;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.tablePayTitle),
      bottomNavigationBar: BottomActionBar(
        loading: _sending,
        actionLabel: switch (_payment) {
          TablePayment.app => l10n.tablePayAmount(due.format(l10n.localeName)),
          TablePayment.cash => l10n.tableCallForCashAction,
        },
        onPressed: _sending ? null : _pay,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          VisitedPlaceCard(visit: visit),
          const SizedBox(height: AmansiSpacing.m),
          TableBalanceCard(paid: visit.paid, due: due),
          for (final payment in TablePayment.values) ...[
            const SizedBox(height: AmansiSpacing.m),
            TablePaymentChoice(
              payment: payment,
              title: payment == TablePayment.app ? l10n.tableBillInAppTitle : l10n.tableBillCashTitle,
              note: payment == TablePayment.app ? l10n.tableBillInAppNote : l10n.tableBillCashNote,
              selected: payment == _payment,
              onSelect: _sending ? null : () => setState(() => _payment = payment),
            ),
          ],
        ],
      ),
    );
  }
}
