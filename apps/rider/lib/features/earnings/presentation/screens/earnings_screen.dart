import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_button.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/earnings_period.dart';
import '../providers/earnings_period_provider.dart';
import '../providers/earnings_summary_provider.dart';
import '../providers/transaction_list_controller.dart';
import '../widgets/balance_card.dart';
import '../widgets/earnings_hero_card.dart';
import '../widgets/transaction_tile.dart';
import 'withdrawal_screen.dart';

class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  static const _loadMoreThreshold = 300.0;

  Future<void> _loadMore(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(transactionListProvider.notifier).loadMore();
    } on ApiException {
      if (context.mounted) showAmansiMessage(context, AppLocalizations.of(context).loadMoreFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(earningsPeriodProvider);
    final summary = ref.watch(earningsSummaryProvider(period));
    final transactions = ref.watch(transactionListProvider);
    return RiderPage(
      title: l10n.earningsTitle,
      trailing: RefreshButton(
        onPrimary: true,
        onPressed: () {
          ref.invalidate(earningsSummaryProvider);
          ref.invalidate(transactionListProvider);
        },
      ),
      bodyColor: AmansiColors.surfaceMuted,
      body: summary.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(earningsSummaryProvider)),
        data: (value) => NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < _loadMoreThreshold) _loadMore(context, ref);
            return false;
          },
          child: ListView(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            children: [
              EarningsHeroCard(period: period, earning: value.earning, tips: value.tips, deliveries: value.deliveries),
              const SizedBox(height: AmansiSpacing.m),
              AmansiTabBar(
                labels: [l10n.periodToday, l10n.periodWeek, l10n.periodMonth],
                selectedIndex: period.index,
                onChanged: (index) => ref.read(earningsPeriodProvider.notifier).state = EarningsPeriod.values[index],
              ),
              const SizedBox(height: AmansiSpacing.m),
              BalanceCard(
                available: value.available,
                periodEarning: value.earning,
                pending: value.pending,
                onWithdraw: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WithdrawalScreen())),
              ),
              const SizedBox(height: AmansiSpacing.l),
              Text(
                l10n.transactionHistory,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.primary),
              ),
              const SizedBox(height: AmansiSpacing.xs),
              ...transactions.when(
                loading: () => [const ShimmerCard()],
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
      ),
    );
  }
}
