import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../core/widgets/filter_chip_bar.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/presentation/open_order_by_id.dart';
import '../../data/payment_filter.dart';
import '../../data/period_choice.dart';
import '../payment_words.dart';
import '../providers/payment_list_providers.dart';
import '../providers/report_providers.dart';
import '../widgets/payment_tile.dart';
import '../widgets/payment_totals_card.dart';
import '../widgets/period_tabs.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> with ApiActionRunner {
  PeriodChoice _choice = PeriodChoice.week;
  PaymentFilter _filter = PaymentFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = paymentListProviders[(_choice, _filter)]!;
    final totalsProvider = paymentTotalsProviders[_choice]!;
    final totals = ref.watch(totalsProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.paymentsTitle),
      body: Column(
        children: [
          PeriodTabs(selected: _choice, onChanged: (choice) => setState(() => _choice = choice)),
          FilterChipBar(
            labels: [for (final filter in PaymentFilter.values) filter.label(l10n)],
            selectedIndex: _filter.index,
            onSelected: (index) => setState(() => _filter = PaymentFilter.values[index]),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey((_choice, _filter)),
              list: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: () => Future.wait([
                ref.read(provider.notifier).refreshQuietly(),
                ref.read(totalsProvider.notifier).refreshQuietly(),
              ]),
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              header: totals == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                      child: PaymentTotalsCard(totals: totals),
                    ),
              empty: AmansiEmptyState(
                icon: AmansiIcons.wallet,
                title: l10n.noPaymentsTitle,
                message: l10n.noPaymentsMessage,
              ),
              builder: (payments) => [
                AmansiSectionCard(
                  child: Column(
                    children: [
                      for (final payment in payments)
                        PaymentTile(
                          key: ValueKey(payment.id),
                          payment: payment,
                          onTap: () => unawaited(run(() => openOrderById(context, ref, payment.orderId))),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
