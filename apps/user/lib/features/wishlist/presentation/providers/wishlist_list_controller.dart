import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/browsing_location_provider.dart';
import 'wishlist_list_state.dart';

class WishlistListController extends AutoDisposeAsyncNotifier<WishlistListState> {
  @override
  Future<WishlistListState> build() async {
    final position = (await ref.watch(browsingLocationProvider.future)).position;
    final page = await ref
        .read(wishlistRepositoryProvider)
        .page(page: 0, latitude: position?.latitude, longitude: position?.longitude);
    return WishlistListState(items: page.items, hasMore: page.hasMore, page: 0);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final position = ref.read(browsingLocationProvider).valueOrNull?.position;
      final next = await ref
          .read(wishlistRepositoryProvider)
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
      await ref.read(wishlistRepositoryProvider).remove(businessId);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

final wishlistListProvider = AsyncNotifierProvider.autoDispose<WishlistListController, WishlistListState>(
  WishlistListController.new,
);
