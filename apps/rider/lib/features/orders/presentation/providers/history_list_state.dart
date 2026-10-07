import '../../../dispatch/data/history_entry_dto.dart';

class HistoryListState {
  const HistoryListState({
    required this.items,
    required this.nextPage,
    required this.hasMore,
    this.loadingMore = false,
  });

  final List<HistoryEntryDto> items;
  final int nextPage;
  final bool hasMore;
  final bool loadingMore;

  HistoryListState copyWith({List<HistoryEntryDto>? items, int? nextPage, bool? hasMore, bool? loadingMore}) =>
      HistoryListState(
        items: items ?? this.items,
        nextPage: nextPage ?? this.nextPage,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
