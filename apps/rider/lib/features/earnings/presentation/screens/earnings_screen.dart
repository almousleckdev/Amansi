import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_button.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/earnings_period.dart';
import '../../data/earnings_summary_dto.dart';
import '../providers/earnings_actions.dart';
import '../providers/earnings_period_provider.dart';
import '../providers/earnings_summary_provider.dart';
import '../providers/transaction_list_controller.dart';
import '../widgets/balance_card.dart';
import '../widgets/earnings_hero_card.dart';
import '../widgets/earnings_hero_skeleton.dart';
import '../widgets/transaction_tile.dart';
import 'withdrawal_screen.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen> {
  static const _loadMoreThreshold = 300.0;

  EarningsSummaryDto? _latest;

  Future<void> _loadMore() async {
    try {
      await ref.read(transactionListProvider.notifier).loadMore();
    } on ApiException {
      if (mounted) {
        showAmansiMessage(context, AppLocalizations.of(context).loadMoreFailed, tone: AmansiMessageTone.error);
      }
    }
  }

  Future<void> _withdraw() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WithdrawalScreen()));
    if (mounted) ref.read(earningsActionsProvider).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(earningsPeriodProvider);
    final summary = ref.watch(earningsSummaryProvider(period));
    final transactions = ref.watch(transactionListProvider);
    final latest = _latest = summary.valueOrNull ?? _latest;
    return RiderPage(
      title: l10n.earningsTitle,
      trailing: RefreshButton(onPrimary: true, onPressed: ref.read(earningsActionsProvider).refresh),
      bodyColor: AmansiColors.surfaceMuted,
      body: latest == null
          ? summary.maybeWhen(
              error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(earningsSummaryProvider)),
              orElse: () => const ShimmerListView(),
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.extentAfter < _loadMoreThreshold) _loadMore();
                return false;
              },
              child: ListView(
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  summary.when(
                    skipError: true,
                    loading: () => const EarningsHeroSkeleton(),
                    error: (error, _) =>
                        ErrorRetryView(error: error, onRetry: () => ref.invalidate(earningsSummaryProvider)),
                    data: (value) => EarningsHeroCard(
                      period: period,
                      earning: value.earning,
                      tips: value.tips,
                      deliveries: value.deliveries,
                    ),
                  ),
                  const SizedBox(height: AmansiSpacing.m),
                  AmansiTabBar(
                    labels: [l10n.periodToday, l10n.periodWeek, l10n.periodMonth],
                    selectedIndex: period.index,
                    onChanged: (index) =>
                        ref.read(earningsPeriodProvider.notifier).state = EarningsPeriod.values[index],
                  ),
                  const SizedBox(height: AmansiSpacing.m),
                  BalanceCard(
                    available: latest.available,
                    periodEarning: summary.valueOrNull?.earning,
                    pending: latest.pending,
                    onWithdraw: () => unawaited(_withdraw()),
                  ),
                  const SizedBox(height: AmansiSpacing.l),
                  Text(
                    l10n.transactionHistory,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                  ),
                  const SizedBox(height: AmansiSpacing.xs),
                  ...transactions.when(
                    loading: () => [for (var row = 0; row < 4; row++) const ShimmerListTile()],
                    error: (error, _) => [
                      ErrorRetryView(error: error, onRetry: () => ref.invalidate(transactionListProvider)),
                    ],
                    data: (state) => state.items.isEmpty
                        ? [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.l),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.noEarningsTitle,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AmansiColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: AmansiSpacing.xs),
                                  Text(
                                    l10n.noEarningsMessage,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: AmansiColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ]
                        : [for (final transaction in state.items) TransactionTile(transaction: transaction)],
                  ),
                ],
              ),
            ),
    );
  }
}
