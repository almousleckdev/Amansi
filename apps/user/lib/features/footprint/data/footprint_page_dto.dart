import 'footprint_entry_dto.dart';

class FootprintPageDto {
  const FootprintPageDto({required this.items, required this.page, required this.size, required this.total});

  factory FootprintPageDto.fromJson(Map<String, dynamic> json) => FootprintPageDto(
    items: [for (final item in json['items'] as List) FootprintEntryDto.fromJson(item as Map<String, dynamic>)],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<FootprintEntryDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
