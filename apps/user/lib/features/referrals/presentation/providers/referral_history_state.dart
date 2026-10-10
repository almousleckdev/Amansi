import '../../data/referral_item_dto.dart';

class ReferralHistoryState {
  const ReferralHistoryState({
    required this.items,
    required this.hasMore,
    required this.page,
    this.loadingMore = false,
  });

  final List<ReferralItemDto> items;
  final bool hasMore;
  final int page;
  final bool loadingMore;

  ReferralHistoryState copyWith({List<ReferralItemDto>? items, bool? hasMore, int? page, bool? loadingMore}) =>
      ReferralHistoryState(
        items: items ?? this.items,
        hasMore: hasMore ?? this.hasMore,
        page: page ?? this.page,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
