import 'history_entry_dto.dart';

class HistoryPageDto {
  const HistoryPageDto({required this.items, required this.page, required this.size, required this.total});

  factory HistoryPageDto.fromJson(Map<String, dynamic> json) => HistoryPageDto(
    items: (json['items'] as List).map((item) => HistoryEntryDto.fromJson(item as Map<String, dynamic>)).toList(),
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<HistoryEntryDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
