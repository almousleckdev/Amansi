class MenuShelf<D> {
  const MenuShelf({required this.id, required this.name, required this.dishes});

  static const unnamedId = 'unnamed';

  final String id;
  final String? name;
  final List<D> dishes;
}
