import 'tip_dto.dart';

class TipPageDto {
  const TipPageDto({required this.items, required this.page, required this.size, required this.total});

  factory TipPageDto.fromJson(Map<String, dynamic> json) => TipPageDto(
    items: [for (final item in json['items'] as List) TipDto.fromJson(item as Map<String, dynamic>)],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<TipDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
