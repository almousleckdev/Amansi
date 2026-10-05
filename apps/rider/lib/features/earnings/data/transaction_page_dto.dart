import 'transaction_dto.dart';

class TransactionPageDto {
  const TransactionPageDto({required this.items, required this.page, required this.size, required this.total});

  factory TransactionPageDto.fromJson(Map<String, dynamic> json) => TransactionPageDto(
    items: (json['items'] as List).map((item) => TransactionDto.fromJson(item as Map<String, dynamic>)).toList(),
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<TransactionDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
