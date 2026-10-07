import '../../data/menu_product_dto.dart';

class MenuSection {
  const MenuSection({required this.id, required this.title, required this.products});

  final String id;
  final String title;
  final List<MenuProductDto> products;
}
