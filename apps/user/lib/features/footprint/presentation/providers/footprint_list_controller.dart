import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import 'footprint_list_state.dart';

class FootprintListController extends AutoDisposeAsyncNotifier<FootprintListState> {
  @override
  Future<FootprintListState> build() async {
    final position = (await ref.watch(browsingLocationProvider.future)).position;
    final page = await ref
        .read(footprintRepositoryProvider)
        .page(page: 0, latitude: position?.latitude, longitude: position?.longitude);
    return FootprintListState(items: page.items, hasMore: page.hasMore, page: 0);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final position = ref.read(browsingLocationProvider).valueOrNull?.position;
      final next = await ref
          .read(footprintRepositoryProvider)
          .page(page: current.page + 1, latitude: position?.latitude, longitude: position?.longitude);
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

  Future<void> remove(String businessId) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.businessId != businessId) item,
        ],
      ),
    );
    try {
      await ref.read(footprintRepositoryProvider).remove(businessId);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }

  Future<void> clear() async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(items: const [], hasMore: false));
    try {
      await ref.read(footprintRepositoryProvider).clear();
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final footprintListProvider = AsyncNotifierProvider.autoDispose<FootprintListController, FootprintListState>(
  FootprintListController.new,
);
