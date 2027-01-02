import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/table_visit.dart';
import '../../data/visit_outcome.dart';
import '../providers/table_visit_provider.dart';
import '../widgets/cash_received_card.dart';
import '../widgets/table_company.dart';
import '../widgets/table_gifts_card.dart';
import '../widgets/table_order_actions.dart';
import '../widgets/table_visit_actions.dart';
import '../widgets/table_visit_header.dart';
import '../widgets/waiter_call_panel.dart';

class TableVisitScreen extends ConsumerStatefulWidget {
  const TableVisitScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<TableVisitScreen> createState() => _TableVisitScreenState();
}

class _TableVisitScreenState extends ConsumerState<TableVisitScreen> with PeriodicRefresh {
  @override
  Duration get refreshInterval => const Duration(seconds: 5);

  @override
  void refreshFromServer() {
    final provider = tableVisitProvider(widget.visitId);
    final known = ref.read(provider);
    if (!ref.read(appInForegroundProvider)() || known.isLoading || known.valueOrNull?.isOpen == false) return;
    ref.invalidate(provider);
  }

  List<Widget> _sections(TableVisit visit) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(vendorAccountProvider).valueOrNull;
    return [
      TableVisitHeader(visit: visit, now: ref.watch(clockProvider)()),
      if (visit.openCall case final call?)
        AmansiSectionCard(
          child: WaiterCallPanel(visitId: visit.id, call: call),
        ),
      if (visit.waiting.isNotEmpty || visit.isShared) TableCompany(visit: visit),
      if (visit.isOpen && visit.gifts.isNotEmpty) TableGiftsCard(visit: visit),
      if (visit.outcome == VisitOutcome.leftUnpaid)
        AmansiReasonCard(
          title: '${l10n.leftUnpaidLabel}, ${visit.unpaidAmount.format(l10n.localeName)}',
          reason: visit.closeReason ?? '',
        ),
      for (final order in visit.orders)
        TableOrderCard(
          key: ValueKey(order.id),
          order: order,
          orderedBy: visit.isShared ? visit.personOf(order.orderedBy)?.name : null,
          actions: order.isInProgress
              ? TableOrderActions(tableNumber: visit.tableNumber, order: order, canCancel: true)
              : null,
        ),
      TableBalanceCard(paid: visit.paid, due: visit.dueInCash),
      if (visit.cash.isNotEmpty)
        CashReceivedCard(
          visit: visit,
          canCorrect: visit.isOpen && (account?.can(VendorPermission.cashCollect) ?? false),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final provider = tableVisitProvider(widget.visitId);
    final found = ref.watch(provider);
    final visit = found.valueOrNull;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: visit == null ? '' : TableOrderStrings.of(context).table(visit.tableNumber)),
      bottomNavigationBar: visit != null && visit.isOpen ? TableVisitActions(visit: visit) : null,
      body: found.when(
        skipError: true,
        loading: () => const ShimmerListView(),
        error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(provider)),
        data: (visit) => AmansiRefreshableList(
          onRefresh: () => ref.refresh(provider.future),
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            for (final section in _sections(visit))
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
