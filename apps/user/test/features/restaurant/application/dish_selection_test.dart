import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/dish_selection.dart';
import 'package:user_app/features/restaurant/application/draft_dish.dart';

DraftDish _dish(String productId, {List<String> optionIds = const [], int quantity = 1}) => DraftDish(
  productId: productId,
  productName: productId,
  optionIds: optionIds,
  optionNames: optionIds,
  quantity: quantity,
  unitPrice: const MoneyDto(amountMinorUnits: 1000, currency: 'XOF'),
);

void main() {
  test('counts the dishes, by product too, whatever the choices', () {
    final selection = DishSelection()
      ..add(_dish('poulet', optionIds: ['alloco'], quantity: 2))
      ..add(_dish('poulet', optionIds: ['riz']))
      ..add(_dish('eau'));

    expect(selection.count, 4);
    expect(selection.countByProduct, {'poulet': 3, 'eau': 1});
    expect(selection.total?.amountMinorUnits, 4000);
  });

  test('taking one away lowers the quantity, then removes the line', () {
    final selection = DishSelection([_dish('eau', quantity: 2)])..takeOne('eau');
    expect(selection.lines.single.quantity, 1);

    selection.takeOne('eau');
    expect(selection.isEmpty, isTrue);

    selection.takeOne('eau');
    expect(selection.isEmpty, isTrue);
  });

  test('a copy can change without touching the original', () {
    final original = DishSelection([_dish('eau')]);

    original.copy().add(_dish('jus'));

    expect(original.count, 1);
  });
}
