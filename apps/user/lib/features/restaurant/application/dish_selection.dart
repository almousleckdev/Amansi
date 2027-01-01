import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'draft_dish.dart';

class DishSelection {
  DishSelection([Iterable<DraftDish> dishes = const []]) : _lines = [...dishes];

  final List<DraftDish> _lines;

  List<DraftDish> get lines => List.unmodifiable(_lines);

  bool get isEmpty => _lines.isEmpty;

  int get count => _lines.fold(0, (sum, dish) => sum + dish.quantity);

  Map<String, int> get countByProduct {
    final counts = <String, int>{};
    for (final dish in _lines) {
      counts.update(dish.productId, (count) => count + dish.quantity, ifAbsent: () => dish.quantity);
    }
    return counts;
  }

  MoneyDto? get total => _lines.isEmpty ? null : _lines.map((dish) => dish.lineTotal).reduce((sum, line) => sum + line);

  DishSelection copy() => DishSelection(_lines);

  void add(DraftDish dish) {
    final index = _lines.indexWhere(dish.sameChoiceAs);
    if (index == -1) {
      _lines.add(dish.withQuantity(dish.quantity));
    } else {
      _lines[index] = _lines[index].withQuantity(_lines[index].quantity + dish.quantity);
    }
  }

  void takeOne(String productId) {
    final index = _lines.lastIndexWhere((dish) => dish.productId == productId);
    if (index == -1) return;
    final dish = _lines[index];
    if (dish.quantity == 1) {
      _lines.removeAt(index);
    } else {
      _lines[index] = dish.withQuantity(dish.quantity - 1);
    }
  }

  void removeAt(int index) => _lines.removeAt(index);
}
