import '../../data/menu_product_dto.dart';

class MenuSection {
  const MenuSection({required this.id, required this.title, required this.products});

  final String id;
  final String title;
  final List<MenuProductDto> products;

  int countIn(Map<String, int> quantities) => products.fold(0, (sum, product) => sum + (quantities[product.id] ?? 0));
}
