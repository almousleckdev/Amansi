import '../../data/tip_dto.dart';

class TipHistoryState {
  const TipHistoryState({required this.items, required this.hasMore, required this.page, this.loadingMore = false});

  final List<TipDto> items;
  final bool hasMore;
  final int page;
  final bool loadingMore;

  TipHistoryState copyWith({List<TipDto>? items, bool? hasMore, int? page, bool? loadingMore}) => TipHistoryState(
    items: items ?? this.items,
    hasMore: hasMore ?? this.hasMore,
    page: page ?? this.page,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}
