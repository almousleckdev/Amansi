import 'inbox_notification.dart';

class InboxListState<T> {
  const InboxListState({required this.items, required this.nextPage, required this.hasMore, this.loadingMore = false});

  final List<InboxNotification<T>> items;
  final int nextPage;
  final bool hasMore;
  final bool loadingMore;

  InboxListState<T> copyWith({List<InboxNotification<T>>? items, int? nextPage, bool? hasMore, bool? loadingMore}) =>
      InboxListState(
        items: items ?? this.items,
        nextPage: nextPage ?? this.nextPage,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
