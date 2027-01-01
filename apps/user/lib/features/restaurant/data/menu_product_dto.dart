import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../core/json/json_list_reader.dart';
import '../../promotions/data/dish_price_promotion_dto.dart';
import 'option_group_dto.dart';

class MenuProductDto {
  const MenuProductDto({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.images,
    required this.optionGroups,
    this.category,
    this.promotion,
    this.isNew = false,
  });

  factory MenuProductDto.fromJson(Map<String, dynamic> json) => MenuProductDto(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
    images: (json['images'] as List).cast<String>(),
    optionGroups: readObjectList(json['optionGroups'], OptionGroupDto.fromJson),
    category: switch (json['category']) {
      final Map<String, dynamic> category => MenuCategory.fromJson(category),
      _ => null,
    },
    promotion: switch (json['promotion']) {
      final Map<String, dynamic> promotion => DishPricePromotionDto.fromJson(promotion),
      _ => null,
    },
    isNew: json['isNew'] as bool? ?? false,
  );

  final String id;
  final String name;
  final String? description;
  final MoneyDto price;
  final List<String> images;
  final List<OptionGroupDto> optionGroups;
  final MenuCategory? category;
  final DishPricePromotionDto? promotion;
  final bool isNew;

  bool get mustChoose => optionGroups.any((group) => group.required);

  MenuProductDto withoutPromotion() => MenuProductDto(
    id: id,
    name: name,
    description: description,
    price: price,
    images: images,
    optionGroups: optionGroups,
    category: category,
    isNew: isNew,
  );

  MoneyDto get currentPrice => promotion?.price ?? price;

  MoneyDto? get formerPrice => promotion?.lowersPrice ?? false ? price : null;

  String? get firstImageUrl => images.isEmpty ? null : images.first;
}
