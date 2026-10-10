import 'referral_item_dto.dart';

class ReferralsPageDto {
  const ReferralsPageDto({required this.items, required this.page, required this.size, required this.total});

  factory ReferralsPageDto.fromJson(Map<String, dynamic> json) => ReferralsPageDto(
    items: [for (final item in json['items'] as List) ReferralItemDto.fromJson(item as Map<String, dynamic>)],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<ReferralItemDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
