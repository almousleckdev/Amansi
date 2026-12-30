import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../core/json/json_list_reader.dart';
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
  );

  final String id;
  final String name;
  final String? description;
  final MoneyDto price;
  final List<String> images;
  final List<OptionGroupDto> optionGroups;
  final MenuCategory? category;

  String? get firstImageUrl => images.isEmpty ? null : images.first;
}
