import '../../../core/money/money_dto.dart';
import '../../home/data/storefront_location_dto.dart';

class RestaurantMenuDto {
  const RestaurantMenuDto({
    required this.location,
    required this.menuGroups,
    required this.uncategorized,
  });

  factory RestaurantMenuDto.fromJson(Map<String, dynamic> json) => RestaurantMenuDto(
        location: StorefrontLocationDto.fromJson(json['location'] as Map<String, dynamic>),
        menuGroups: _list(json['menuGroups'], MenuGroupDto.fromJson),
        uncategorized: _list(json['uncategorized'], MenuProductDto.fromJson),
      );

  final StorefrontLocationDto location;
  final List<MenuGroupDto> menuGroups;
  final List<MenuProductDto> uncategorized;

  Iterable<MenuProductDto> get allProducts =>
      [...menuGroups.expand((group) => group.products), ...uncategorized];
}

class MenuGroupDto {
  const MenuGroupDto({required this.id, required this.name, required this.products});

  factory MenuGroupDto.fromJson(Map<String, dynamic> json) => MenuGroupDto(
        id: json['id'] as String,
        name: json['name'] as String,
        products: _list(json['products'], MenuProductDto.fromJson),
      );

  final String id;
  final String name;
  final List<MenuProductDto> products;
}

class MenuProductDto {
  const MenuProductDto({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.images,
    required this.optionGroups,
  });

  factory MenuProductDto.fromJson(Map<String, dynamic> json) => MenuProductDto(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
        images: (json['images'] as List).cast<String>(),
        optionGroups: _list(json['optionGroups'], OptionGroupDto.fromJson),
      );

  final String id;
  final String name;
  final String? description;
  final MoneyDto price;
  final List<String> images;
  final List<OptionGroupDto> optionGroups;

  String? get firstImageUrl => images.isEmpty ? null : images.first;
}

class OptionGroupDto {
  const OptionGroupDto({
    required this.id,
    required this.name,
    required this.required,
    required this.minSelections,
    required this.maxSelections,
    required this.options,
  });

  factory OptionGroupDto.fromJson(Map<String, dynamic> json) => OptionGroupDto(
        id: json['id'] as String,
        name: json['name'] as String,
        required: json['required'] as bool,
        minSelections: json['minSelections'] as int,
        maxSelections: json['maxSelections'] as int,
        options: _list(json['options'], OptionDto.fromJson),
      );

  final String id;
  final String name;
  final bool required;
  final int minSelections;
  final int maxSelections;
  final List<OptionDto> options;

  bool get isSingleChoice => maxSelections == 1;
}

class OptionDto {
  const OptionDto({required this.id, required this.name, required this.priceDelta});

  factory OptionDto.fromJson(Map<String, dynamic> json) => OptionDto(
        id: json['id'] as String,
        name: json['name'] as String,
        priceDelta: MoneyDto.fromJson(json['priceDelta'] as Map<String, dynamic>),
      );

  final String id;
  final String name;
  final MoneyDto priceDelta;
}

List<T> _list<T>(Object? json, T Function(Map<String, dynamic>) parse) =>
    (json as List).map((item) => parse(item as Map<String, dynamic>)).toList();
