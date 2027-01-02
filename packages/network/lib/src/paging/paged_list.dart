import 'api_page.dart';

class PagedList<T> {
  const PagedList({
    required this.items,
    required this.page,
    required this.hasMore,
    this.total = 0,
    this.loadingMore = false,
  });

  factory PagedList.first(ApiPage<T> page) =>
      PagedList(items: page.items, page: page.page, hasMore: page.hasMore, total: page.total);

  PagedList.none() : items = const [], page = 0, hasMore = false, total = 0, loadingMore = false;

  final List<T> items;
  final int page;
  final bool hasMore;
  final int total;
  final bool loadingMore;

  PagedList<T> loading(bool loadingMore) =>
      PagedList(items: items, page: page, hasMore: hasMore, total: total, loadingMore: loadingMore);

  PagedList<T> followedBy(ApiPage<T> next, Object Function(T item) idOf) {
    final known = items.map(idOf).toSet();
    return PagedList(
      items: [...items, ...next.items.where((item) => !known.contains(idOf(item)))],
      page: next.page,
      hasMore: next.hasMore,
      total: next.total,
    );
  }

  PagedList<T> without(bool Function(T item) matches) {
    final kept = items.where((item) => !matches(item)).toList();
    return PagedList(
      items: kept,
      page: page,
      hasMore: hasMore,
      total: total - (items.length - kept.length),
      loadingMore: loadingMore,
    );
  }

  PagedList<T> mapped(T Function(T item) change) => PagedList(
    items: items.map(change).toList(),
    page: page,
    hasMore: hasMore,
    total: total,
    loadingMore: loadingMore,
  );
}
