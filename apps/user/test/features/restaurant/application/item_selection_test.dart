import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/restaurant/application/item_selection.dart';
import 'package:user_app/features/restaurant/data/menu_product_dto.dart';
import 'package:user_app/features/restaurant/data/option_group_dto.dart';
import 'package:user_app/features/restaurant/data/option_dto.dart';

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

  test('a required single-choice group with 4 or fewer options is the merged size group', () {
    final selection = ItemSelection(_product([size]));
    expect(selection.mergedSizeGroup, size);
    expect(selection.remainingOptionGroups, isEmpty);
  });

  test('a required single-choice group with more than 4 options is not merged', () {
    final manyOptions = _group(
      'variant',
      required: true,
      min: 1,
      max: 1,
      options: [for (var i = 0; i < 5; i++) _option('opt-$i', 0)],
    );
    final selection = ItemSelection(_product([manyOptions]));
    expect(selection.mergedSizeGroup, isNull);
    expect(selection.remainingOptionGroups, [manyOptions]);
  });

  test('a multi-select group is not merged even if required', () {
    final multi = _group('toppings', required: true, min: 1, max: 3, options: [_option('cheese', 100)]);
    final selection = ItemSelection(_product([multi]));
    expect(selection.mergedSizeGroup, isNull);
    expect(selection.remainingOptionGroups, [multi]);
  });

  test('an optional single-choice group is not merged', () {
    final optionalSize = _group('size', required: false, min: 0, max: 1, options: [_option('s', 0)]);
    final selection = ItemSelection(_product([optionalSize]));
    expect(selection.mergedSizeGroup, isNull);
    expect(selection.remainingOptionGroups, [optionalSize]);
  });

  test('only the first eligible group is merged; a second stays in remainingOptionGroups', () {
    final spice = _group('spice', required: true, min: 1, max: 1, options: [_option('mild', 0), _option('hot', 0)]);
    final selection = ItemSelection(_product([size, spice]));
    expect(selection.mergedSizeGroup, size);
    expect(selection.remainingOptionGroups, [spice]);
  });

  test('a product with no option groups has no merged group and nothing remaining', () {
    final selection = ItemSelection(_product(const []));
    expect(selection.mergedSizeGroup, isNull);
    expect(selection.remainingOptionGroups, isEmpty);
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
}
