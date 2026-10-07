import '../../../core/json/json_list_reader.dart';
import 'menu_product_dto.dart';

class MenuGroupDto {
  const MenuGroupDto({required this.id, required this.name, required this.products});

  factory MenuGroupDto.fromJson(Map<String, dynamic> json) => MenuGroupDto(
    id: json['id'] as String,
    name: json['name'] as String,
    products: readObjectList(json['products'], MenuProductDto.fromJson),
  );

  final String id;
  final String name;
  final List<MenuProductDto> products;
}
