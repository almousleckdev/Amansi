import 'wishlist_entry_dto.dart';

class WishlistPageDto {
  const WishlistPageDto({required this.items, required this.page, required this.size, required this.total});

  factory WishlistPageDto.fromJson(Map<String, dynamic> json) => WishlistPageDto(
    items: [
      for (final item in json['items'] as List) WishlistEntryDto.fromJson(item as Map<String, dynamic>),
    ],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<WishlistEntryDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
