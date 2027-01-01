import '../../../core/json/json_list_reader.dart';
import 'promoted_dish_dto.dart';
import 'promoted_menu_dto.dart';

class CampaignDto {
  const CampaignDto({
    required this.id,
    required this.headline,
    required this.until,
    required this.restaurantCount,
    required this.dishes,
    required this.wholeMenus,
  });

  factory CampaignDto.fromJson(Map<String, dynamic> json) => CampaignDto(
    id: json['id'] as String,
    headline: json['headline'] as String,
    until: DateTime.parse(json['until'] as String),
    restaurantCount: (json['restaurantCount'] as num).toInt(),
    dishes: readObjectList(json['dishes'], PromotedDishDto.fromJson),
    wholeMenus: readObjectList(json['wholeMenus'], PromotedMenuDto.fromJson),
  );

  final String id;
  final String headline;
  final DateTime until;
  final int restaurantCount;
  final List<PromotedDishDto> dishes;
  final List<PromotedMenuDto> wholeMenus;
}
