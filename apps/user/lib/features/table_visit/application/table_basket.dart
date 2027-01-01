import '../../restaurant/application/dish_selection.dart';

class TableBasket {
  const TableBasket({required this.dishes, required this.requestId});

  final DishSelection dishes;
  final String requestId;
}
