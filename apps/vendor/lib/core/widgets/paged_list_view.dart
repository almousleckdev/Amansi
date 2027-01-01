import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_error_retry.dart';

class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.list,
    required this.onRetry,
    required this.onRefresh,
    required this.onLoadMore,
    required this.empty,
    required this.builder,
    this.header,
  });

  static const _loadBefore = 240.0;

  final AsyncValue<PagedList<T>> list;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final Widget empty;
  final List<Widget> Function(List<T> items) builder;
  final Widget? header;

  bool _loadWhenNearTheEnd(ScrollNotification notification) {
    if (notification.metrics.extentAfter < _loadBefore) onLoadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) => list.when(
    skipLoadingOnRefresh: true,
    loading: () => const ShimmerListView(),
    error: (error, _) => ApiErrorRetry(error: error, onRetry: onRetry),
    data: (loaded) => NotificationListener<ScrollNotification>(
      onNotification: _loadWhenNearTheEnd,
      child: AmansiRefreshableList(
        onRefresh: onRefresh,
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          ?header,
          if (loaded.items.isEmpty) empty else ...builder(loaded.items),
          if (loaded.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
        ],
      ),
    ),
  );
}
