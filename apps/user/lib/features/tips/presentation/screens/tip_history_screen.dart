import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/tip_history_controller.dart';
import '../widgets/tip_history_tile.dart';

class TipHistoryScreen extends ConsumerWidget {
  const TipHistoryScreen({super.key});

  static const listKey = Key('tip_history_list');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.tipHistoryTitle),
      body: ref
          .watch(tipHistoryProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(tipHistoryProvider)),
            data: (state) {
              if (state.items.isEmpty) {
                return Center(
                  child: AmansiEmptyState(
                    icon: AmansiIcons.orders,
                    title: l10n.tipHistoryEmpty,
                    message: l10n.tipHistoryEmptyMessage,
                  ),
                );
              }
              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 240) ref.read(tipHistoryProvider.notifier).loadMore();
                  return false;
                },
                child: AmansiRefreshableList(
                  key: listKey,
                  onRefresh: () => refreshOrExplain(context, () async {
                    ref.invalidate(tipHistoryProvider);
                    await ref.read(tipHistoryProvider.future);
                  }),
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  children: [
                    for (final tip in state.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                        child: TipHistoryTile(key: ValueKey(tip.id), tip: tip),
                      ),
                    if (state.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
                  ],
                ),
              );
            },
          ),
    );
  }
}
