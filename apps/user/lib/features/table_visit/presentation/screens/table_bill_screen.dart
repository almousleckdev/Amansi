import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/table_share.dart';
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
  static const _changedCodes = {
    'TOTAL_CHANGED',
    'TABLE_NOTHING_DUE',
    'TABLE_ORDER_IN_PROGRESS',
    'TABLE_PAYMENT_IN_PROGRESS',
    'TABLE_VISIT_CLOSED',
  };

  late TableShare _share = widget.visit.shares.firstWhere((share) => share.canPay);
  TablePayment _payment = TablePayment.app;
  bool _sending = false;

  Future<bool> _settle() async {
    if (_payment == TablePayment.app) return payTableBill(context, widget.visit.id, _share);
    await ref.read(tableVisitRepositoryProvider).askToPayInCash(widget.visit.id, wholeTable: _share.wholeTable);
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

  String _shareNote(AppLocalizations l10n, TableShare share) {
    final amount = share.amount.format(l10n.localeName);
    if (!share.canPay) return l10n.tableShareNotServed(amount);
    if (!share.wholeTable) return amount;
    final strings = TableOrderStrings.of(context);
    return l10n.tableShareWithFriends(amount, widget.visit.friendsWhoOwe.map(strings.nameOf).join(', '));
  }

  List<Widget> _whatToPay(AppLocalizations l10n) => [
    for (final share in widget.visit.shares)
      TablePaymentChoice(
        icon: share.wholeTable ? AmansiIcons.table : AmansiIcons.profile,
        title: share.wholeTable ? l10n.tableShareWhole : l10n.tableMyDishes,
        note: _shareNote(l10n, share),
        selected: share.wholeTable == _share.wholeTable,
        onSelect: _sending || !share.canPay ? null : () => setState(() => _share = share),
      ),
    Text(l10n.tableHowToPay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visit = widget.visit;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.tablePayTitle),
      bottomNavigationBar: BottomActionBar(
        loading: _sending,
        actionLabel: switch (_payment) {
          TablePayment.app => l10n.tablePayAmount(_share.amount.format(l10n.localeName)),
          TablePayment.cash => l10n.tableCallForCashAction,
        },
        onPressed: _sending ? null : _pay,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          for (final section in [
            VisitedPlaceCard(visit: visit),
            if (visit.shares.length > 1)
              ..._whatToPay(l10n)
            else
              TableBalanceCard(paid: visit.paid, due: _share.amount),
            for (final payment in TablePayment.values)
              TablePaymentChoice(
                icon: payment == TablePayment.app ? AmansiIcons.card : AmansiIcons.wallet,
                title: payment == TablePayment.app ? l10n.tableBillInAppTitle : l10n.tableBillCashTitle,
                note: payment == TablePayment.app ? l10n.tableBillInAppNote : l10n.tableBillCashNote,
                selected: payment == _payment,
                onSelect: _sending ? null : () => setState(() => _payment = payment),
              ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
              child: section,
            ),
        ],
      ),
    );
  }
}
