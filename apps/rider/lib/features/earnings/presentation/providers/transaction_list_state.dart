import '../../data/transaction_dto.dart';

class TransactionListState {
  const TransactionListState({
    required this.items,
    required this.nextPage,
    required this.hasMore,
    this.loadingMore = false,
  });

  final List<TransactionDto> items;
  final int nextPage;
  final bool hasMore;
  final bool loadingMore;

  TransactionListState copyWith({List<TransactionDto>? items, int? nextPage, bool? hasMore, bool? loadingMore}) =>
      TransactionListState(
        items: items ?? this.items,
        nextPage: nextPage ?? this.nextPage,
        hasMore: hasMore ?? this.hasMore,
        loadingMore: loadingMore ?? this.loadingMore,
      );
}
