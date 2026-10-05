import '../../data/notification_dto.dart';

class NotificationListState {
  const NotificationListState({
    required this.items,
    required this.nextPage,
    required this.hasMore,
    this.loadingMore = false,
  });

  final List<NotificationDto> items;
  final int nextPage;
  final bool hasMore;
  final bool loadingMore;

  NotificationListState copyWith({List<NotificationDto>? items, int? nextPage, bool? hasMore, bool? loadingMore}) =>
      NotificationListState(
        items: items ?? this.items,
        nextPage: nextPage ?? this.nextPage,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
