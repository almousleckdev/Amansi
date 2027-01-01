import '../../data/menu_product_dto.dart';

class MenuSection {
  const MenuSection({required this.id, required this.title, required this.products});

  final String id;
  final String title;
  final List<MenuProductDto> products;

  int countIn(Map<String, int> quantities) => products.fold(0, (sum, product) => sum + (quantities[product.id] ?? 0));

  MenuSection matching(String text) => _with([
    for (final product in products)
      if (product.name.toLowerCase().contains(text)) product,
  ]);

  MenuSection atFullPrice() => _with([for (final product in products) product.withoutPromotion()]);

  MenuSection _with(List<MenuProductDto> products) => MenuSection(id: id, title: title, products: products);
}
