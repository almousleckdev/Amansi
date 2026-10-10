import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import 'referral_history_state.dart';

class ReferralHistoryController extends AutoDisposeAsyncNotifier<ReferralHistoryState> {
  @override
  Future<ReferralHistoryState> build() async {
    final page = await ref.read(referralRepositoryProvider).history(page: 0);
    return ReferralHistoryState(items: page.items, hasMore: page.hasMore, page: 0);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await ref.read(referralRepositoryProvider).history(page: current.page + 1);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...next.items],
          hasMore: next.hasMore,
          page: current.page + 1,
          loadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }
}

final referralHistoryProvider = AsyncNotifierProvider.autoDispose<ReferralHistoryController, ReferralHistoryState>(
  ReferralHistoryController.new,
);
