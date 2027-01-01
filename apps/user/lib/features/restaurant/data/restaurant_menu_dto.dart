import '../../../core/json/json_list_reader.dart';
import '../../home/data/storefront_location_dto.dart';
import 'menu_group_dto.dart';
import 'menu_product_dto.dart';

class RestaurantMenuDto {
  const RestaurantMenuDto({required this.location, required this.menuGroups, required this.uncategorized});

  factory RestaurantMenuDto.fromJson(Map<String, dynamic> json) => RestaurantMenuDto(
    location: StorefrontLocationDto.fromJson(json['location'] as Map<String, dynamic>),
    menuGroups: readObjectList(json['menuGroups'], MenuGroupDto.fromJson),
    uncategorized: readObjectList(json['uncategorized'], MenuProductDto.fromJson),
  );

  final StorefrontLocationDto location;
  final List<MenuGroupDto> menuGroups;
  final List<MenuProductDto> uncategorized;

  Iterable<MenuProductDto> get allProducts => [...menuGroups.expand((group) => group.products), ...uncategorized];

  List<MenuProductDto> get promotedProducts => {
    for (final product in allProducts)
      if (product.promotion != null) product.id: product,
  }.values.toList();
}
