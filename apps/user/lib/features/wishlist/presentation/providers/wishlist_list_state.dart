import '../../data/wishlist_entry_dto.dart';

class WishlistListState {
  const WishlistListState({required this.items, required this.hasMore, required this.page, this.loadingMore = false});

  final List<WishlistEntryDto> items;
  final bool hasMore;
  final int page;
  final bool loadingMore;

  WishlistListState copyWith({List<WishlistEntryDto>? items, bool? hasMore, int? page, bool? loadingMore}) =>
      WishlistListState(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        page: page ?? this.page,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
