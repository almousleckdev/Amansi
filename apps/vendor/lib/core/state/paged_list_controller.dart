import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_page.dart';
import 'paged_list.dart';
import 'refreshable_controller.dart';

abstract class PagedListController<T> extends RefreshableController<PagedList<T>> {
  static const pageSize = 20;

  Future<ApiPage<T>> loadPage(int page);

  Object idOf(T item);

  @override
  Future<PagedList<T>> load() async => PagedList.first(await loadPage(0));

  Future<void> refreshUnlessScrolled() async {
    if ((state.valueOrNull?.page ?? 0) == 0) await refreshQuietly();
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (state.isLoading || current == null || !current.hasMore || current.loadingMore) return;
    final link = ref.keepAlive();
    state = AsyncData(current.loading(true));
    try {
      final next = await loadPage(current.page + 1);
      _finishLoadingMore((latest) => latest.followedBy(next, idOf));
    } on ApiException {
      _finishLoadingMore((latest) => latest.loading(false));
    } finally {
      link.close();
    }
  }

  void _finishLoadingMore(PagedList<T> Function(PagedList<T> latest) apply) {
    final latest = state.valueOrNull;
    if (!state.isLoading && latest != null && latest.loadingMore) state = AsyncData(apply(latest));
  }
}
