import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/item_selection.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';

import '../../promotions/support/fake_promotions_repository.dart';
import '../support/fakes.dart';

MoneyDto _xof(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

OptionDto _option(String id, int delta) => OptionDto(id: id, name: id, priceDelta: _xof(delta));

OptionGroupDto _group(
  String id, {
  required bool required,
  required int min,
  required int max,
  required List<OptionDto> options,
}) => OptionGroupDto(id: id, name: id, required: required, minSelections: min, maxSelections: max, options: options);

MenuProductDto _product(List<OptionGroupDto> groups, {int price = 2000}) =>
    MenuProductDto(id: 'p-1', name: 'Burger', price: _xof(price), images: const [], optionGroups: groups);

void main() {
  final size = _group('size', required: true, min: 1, max: 1, options: [_option('regular', 0), _option('large', 500)]);
  final extras = _group(
    'extras',
    required: false,
    min: 0,
    max: 2,
    options: [_option('cheese', 200), _option('bacon', 300), _option('egg', 150)],
  );

  test('the chosen names follow the order of the menu, not of the taps', () {
    final selection = ItemSelection(_product([size, extras]))
      ..toggle(extras, 'bacon')
      ..toggle(extras, 'cheese')
      ..toggle(size, 'large');

    expect(selection.selectedOptionNames, ['large', 'cheese', 'bacon']);
  });

  test('a product without options is valid at quantity one', () {
    final selection = ItemSelection(_product(const []));

    expect(selection.isValid, isTrue);
    expect(selection.quantity, 1);
    expect(selection.unitPrice, _xof(2000));
  });

  test('is invalid until every required group reaches its minimum', () {
    final selection = ItemSelection(_product([size, extras]));

    expect(selection.isValid, isFalse);
    expect(selection.missingRequiredGroups.map((group) => group.id), ['size']);

    selection.toggle(size, 'regular');

    expect(selection.isValid, isTrue);
    expect(selection.missingRequiredGroups, isEmpty);
  });

  test('a single-choice group replaces its selection', () {
    final selection = ItemSelection(_product([size]));

    selection.toggle(size, 'regular');
    selection.toggle(size, 'large');

    expect(selection.selectedOptionIds, ['large']);
  });

  test('a multi-choice group toggles options off and stops at its maximum', () {
    final selection = ItemSelection(_product([extras]));

    selection.toggle(extras, 'cheese');
    selection.toggle(extras, 'bacon');
    selection.toggle(extras, 'egg');

    expect(selection.selectedOptionIds, ['cheese', 'bacon']);
    expect(selection.canSelectMore(extras), isFalse);

    selection.toggle(extras, 'cheese');

    expect(selection.selectedOptionIds, ['bacon']);
    expect(selection.canSelectMore(extras), isTrue);
  });

  test('the estimated total adds option deltas and multiplies by quantity', () {
    final selection = ItemSelection(_product([size, extras]));
    selection.toggle(size, 'large');
    selection.toggle(extras, 'cheese');
    selection.incrementQuantity();
    selection.incrementQuantity();

    expect(selection.unitPrice, _xof(2700));
    expect(selection.quantity, 3);
    expect(selection.total, _xof(8100));
  });

  test('quantity never goes below one', () {
    final selection = ItemSelection(_product(const []));

    selection.decrementQuantity();

    expect(selection.quantity, 1);
  });

  test('quantity stops at the line limit', () {
    final selection = ItemSelection(_product(const []));

    for (var i = 0; i < ItemSelection.maxQuantity + 5; i++) {
      selection.incrementQuantity();
    }

    expect(selection.quantity, ItemSelection.maxQuantity);
  });

  test('a promotion is taken off once, so the amount shown is never below what is paid', () {
    final selection = ItemSelection(
      buildProduct(price: 6500, optionGroups: [buildSizeGroup()], promotion: buildDishPrice(price: 5200)),
    )..toggle(buildSizeGroup(), 'large');

    expect(selection.currentUnitPrice, xof(5700));
    selection.incrementQuantity();
    expect(selection.total, xof(12700));
  });
}
