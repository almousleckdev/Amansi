import 'api_page.dart';

class PagedList<T> {
  const PagedList({required this.items, required this.page, required this.hasMore, this.loadingMore = false});

  factory PagedList.first(ApiPage<T> page) => PagedList(items: page.items, page: page.page, hasMore: page.hasMore);

  final List<T> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  PagedList<T> loading(bool loadingMore) =>
      PagedList(items: items, page: page, hasMore: hasMore, loadingMore: loadingMore);

  PagedList<T> followedBy(ApiPage<T> next, Object Function(T item) idOf) {
    final known = items.map(idOf).toSet();
    return PagedList(
      items: [...items, ...next.items.where((item) => !known.contains(idOf(item)))],
      page: next.page,
      hasMore: next.hasMore,
    );
  }

  PagedList<T> mapped(T Function(T item) change) =>
      PagedList(items: items.map(change).toList(), page: page, hasMore: hasMore, loadingMore: loadingMore);
}
