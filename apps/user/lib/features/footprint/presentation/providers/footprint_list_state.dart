import '../../data/footprint_entry_dto.dart';

class FootprintListState {
  const FootprintListState({required this.items, required this.hasMore, required this.page, this.loadingMore = false});

  final List<FootprintEntryDto> items;
  final bool hasMore;
  final int page;
  final bool loadingMore;

  FootprintListState copyWith({List<FootprintEntryDto>? items, bool? hasMore, int? page, bool? loadingMore}) =>
      FootprintListState(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        page: page ?? this.page,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
