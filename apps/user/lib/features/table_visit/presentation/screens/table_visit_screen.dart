import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/table_place.dart';
import '../../data/table_visit.dart';
import '../providers/open_table_visits_provider.dart';
import '../providers/table_visit_provider.dart';
import '../widgets/cash_asked_card.dart';
import '../widgets/my_table_order_card.dart';
import '../widgets/table_company.dart';
import '../widgets/visited_place_card.dart';
import '../widgets/waiter_call.dart';
import 'table_bill_screen.dart';
import 'table_menu_screen.dart';
import 'table_receipt_screen.dart';

class TableVisitScreen extends ConsumerStatefulWidget {
  const TableVisitScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<TableVisitScreen> createState() => _TableVisitScreenState();
}

class _TableVisitScreenState extends ConsumerState<TableVisitScreen> with PeriodicRefresh {
  late final _provider = tableVisitProvider(widget.visitId);

  @override
  Duration get refreshInterval => const Duration(seconds: 5);

  @override
  void refreshFromServer() {
    final known = ref.read(_provider);
    if (known.isLoading || known.valueOrNull?.isOpen == false) return;
    ref.invalidate(_provider);
  }

  void _go(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Widget? _bottomBar(AppLocalizations l10n, TableVisit visit) {
    final shares = visit.shares;
    final buttons = [
      if (visit.canPayNow)
        AmansiButton(
          label: shares.length == 1
              ? l10n.tablePayAmount(shares.single.amount.format(l10n.localeName))
              : l10n.tablePayTitle,
          onPressed: () => _go(TableBillScreen(visit: visit)),
        ),
      if (visit.isOpen && (visit.me?.isPresent ?? true))
        AmansiButton(
          label: l10n.tableAddDishes,
          secondary: visit.canPayNow,
          onPressed: () => _go(TableMenuScreen(place: TablePlace.visited(visit))),
        ),
      if (visit.hasReceipt)
        AmansiButton(
          label: l10n.tableSeeReceipt,
          secondary: visit.isOpen,
          onPressed: () => _go(TableReceiptScreen(visit: visit)),
        ),
    ];
    if (buttons.isEmpty) return null;
    return AmansiBottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.s,
        children: buttons,
      ),
    );
  }

  String? _balanceNote(AppLocalizations l10n, TableVisit visit) {
    if (!visit.isOpen || visit.shares.isEmpty) return null;
    if (visit.isPaidByAFriend) {
      final payer = visit.personOf(visit.openPayment?.payerId)?.name ?? TableOrderStrings.of(context).guest;
      return l10n.tableFriendIsPaying(payer);
    }
    return visit.shares.any((share) => share.canPay) ? null : l10n.tablePayCashAtEnd;
  }

  List<Widget> _sections(AppLocalizations l10n, TableVisit visit) {
    final mayCall = visit.isOpen && visit.orders.isNotEmpty && (visit.me?.isPresent ?? true);
    final note = _balanceNote(l10n, visit);
    return [
      VisitedPlaceCard(
        visit: visit,
        footer: mayCall ? WaiterCall(visit: visit) : null,
      ),
      if (visit.waiting.isNotEmpty || visit.isShared) TableCompany(visit: visit),
      if (visit.waitsForCash) CashAskedCard(visit: visit),
      for (final order in visit.orders.reversed)
        if (visit.isMine(order))
          MyTableOrderCard(
            key: ValueKey(order.id),
            visitId: visit.id,
            order: order,
            orderedBy: visit.isShared ? TableOrderStrings.of(context).you : null,
          )
        else
          TableOrderCard(
            key: ValueKey(order.id),
            order: order,
            orderedBy: visit.personOf(order.orderedBy)?.name ?? TableOrderStrings.of(context).guest,
          ),
      TableBalanceCard(
        paid: visit.paid,
        due: visit.dueInCash,
        children: [if (note != null) Text(note, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted))],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final found = ref.watch(_provider);
    final visit = found.valueOrNull;
    ref.listen(_provider, (before, now) {
      if (before?.valueOrNull?.isOpen != now.valueOrNull?.isOpen) ref.invalidate(openTableVisitsProvider);
    });
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: visit == null ? '' : l10n.tableNumber(visit.tableNumber)),
      bottomNavigationBar: visit == null ? null : _bottomBar(l10n, visit),
      body: found.whenKeepingData(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(_provider)),
        data: (visit) => AmansiRefreshableList(
          onRefresh: () => refreshOrExplain(context, () => ref.refresh(_provider.future)),
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            for (final section in _sections(l10n, visit))
              Padding(
                key: section.key,
                padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                child: section,
              ),
          ],
        ),
      ),
    );
  }
}
