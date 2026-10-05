import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/history_outcome.dart';
import '../providers/history_list_controller.dart';
import 'order_card.dart';
import 'order_tag_tone.dart';
import 'orders_empty_state.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key, required this.outcome});

  static const _loadMoreThreshold = 300.0;

  final HistoryOutcome outcome;

  Future<void> _loadMore(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(historyListProvider(outcome).notifier).loadMore();
    } on ApiException {
      if (context.mounted) showAmansiMessage(context, AppLocalizations.of(context).loadMoreFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(historyListProvider(outcome));
    final delivered = outcome == HistoryOutcome.delivered;
    return list.when(
      loading: () => const ShimmerListView(itemCount: 5),
      error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(historyListProvider(outcome))),
      data: (state) {
        if (state.items.isEmpty) {
          return OrdersEmptyState(title: delivered ? l10n.noCompletedDeliveries : l10n.noCancelledDeliveries);
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < _loadMoreThreshold) _loadMore(context, ref);
            return false;
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, AmansiSpacing.l),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            itemBuilder: (context, index) {
              final entry = state.items[index];
              return OrderCard(
                reference: entry.orderReference,
                statusLabel: delivered ? l10n.statusDelivered : l10n.statusCancelled,
                tone: delivered ? OrderTagTone.success : OrderTagTone.danger,
                restaurantName: entry.pickupName,
                leg: entry.delivery,
                earning: entry.driverEarning,
                time: entry.endedAt ?? entry.assignedAt,
              );
            },
          ),
        );
      },
    );
  }
}
