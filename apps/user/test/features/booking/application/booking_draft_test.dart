import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/money/money_dto.dart';
import 'package:user_app/features/booking/application/booking_draft.dart';
import 'package:user_app/features/booking/data/booking_dtos.dart';
import 'package:user_app/features/restaurant/application/item_selection.dart';
import 'package:user_app/features/restaurant/data/restaurant_menu_dto.dart';

SlotDto _slot({bool available = true, String at = '2026-10-10T19:00:00Z'}) =>
    SlotDto(startsAt: DateTime.parse(at), available: available, remainingSeats: available ? 10 : 0);

DraftDish _dish({String productId = 'p-1', List<String> optionIds = const [], int quantity = 1, int price = 2500}) =>
    DraftDish(
      productId: productId,
      productName: 'Poulet braisé',
      optionIds: optionIds,
      optionNames: const [],
      quantity: quantity,
      unitPrice: MoneyDto(amountMinorUnits: price, currency: 'XOF'),
    );

BookingDraft _readyDraft() {
  final draft = BookingDraft(contactPhone: '70000001');
  draft.changeDate(DateTime(2026, 10, 10));
  draft.chooseSlot(_slot());
  return draft;
}

void main() {
  test('starts for two guests at dinner with no date, slot or dishes', () {
    final draft = BookingDraft(contactPhone: '');

    expect(draft.partySize, 2);
    expect(draft.occasion, Occasion.dinner);
    expect(draft.date, isNull);
    expect(draft.slot, isNull);
    expect(draft.dishes, isEmpty);
    expect(draft.isReady, isFalse);
  });

  test('is ready once a date, an available slot and a valid phone are chosen', () {
    expect(_readyDraft().isReady, isTrue);
  });

  test('is not ready without a slot, with an unavailable slot, or with a bad phone', () {
    final noSlot = BookingDraft(contactPhone: '70000001')..changeDate(DateTime(2026, 10, 10));
    expect(noSlot.isReady, isFalse);

    final full = BookingDraft(contactPhone: '70000001')
      ..changeDate(DateTime(2026, 10, 10))
      ..chooseSlot(_slot(available: false));
    expect(full.isReady, isFalse);

    final badPhone = _readyDraft()..contactPhone = '123';
    expect(badPhone.isReady, isFalse);
  });

  test('changing the date forgets the chosen slot', () {
    final draft = _readyDraft();

    draft.changeDate(DateTime(2026, 10, 11));

    expect(draft.slot, isNull);
    expect(draft.isReady, isFalse);
  });

  test('changing the number of guests forgets the chosen slot because room may differ', () {
    final draft = _readyDraft();

    draft.changePartySize(6);

    expect(draft.partySize, 6);
    expect(draft.slot, isNull);
  });

  test('the party stays between one and the maximum', () {
    final draft = BookingDraft(contactPhone: '');

    draft.changePartySize(0);
    expect(draft.partySize, 1);

    draft.changePartySize(BookingDraft.maxPartySize + 5);
    expect(draft.partySize, BookingDraft.maxPartySize);
  });

  test('the same dish with the same options adds up instead of repeating', () {
    final draft = BookingDraft(contactPhone: '');

    draft.addDish(_dish(optionIds: ['o-1'], quantity: 2));
    draft.addDish(_dish(optionIds: ['o-1'], quantity: 3));
    draft.addDish(_dish(optionIds: ['o-2'], quantity: 1));

    expect(draft.dishes, hasLength(2));
    expect(draft.dishes.first.quantity, 5);
  });

  test('a dish quantity never passes the limit', () {
    final draft = BookingDraft(contactPhone: '');

    draft.addDish(_dish(quantity: 15));
    draft.addDish(_dish(quantity: 15));

    expect(draft.dishes.single.quantity, DraftDish.maxQuantity);
  });

  test('a dish can be removed again', () {
    final draft = BookingDraft(contactPhone: '')
      ..addDish(_dish())
      ..addDish(_dish(productId: 'p-2'));

    draft.removeDish(0);

    expect(draft.dishes.single.productId, 'p-2');
  });

  test('the estimated total adds every dish and is nothing without dishes', () {
    final draft = BookingDraft(contactPhone: '');
    expect(draft.estimatedTotal, isNull);

    draft.addDish(_dish(quantity: 2, price: 3000));
    draft.addDish(_dish(productId: 'p-2', quantity: 1, price: 1500));

    expect(draft.estimatedTotal?.amountMinorUnits, 7500);
  });

  test('builds the request with the date, the slot time and the full phone number', () {
    final draft = BookingDraft(contactPhone: '70000001')
      ..changePartySize(4)
      ..changeDate(DateTime(2026, 10, 10))
      ..chooseSlot(_slot())
      ..occasion = Occasion.birthday
      ..note = '  Un gâteau  '
      ..addDish(_dish(optionIds: ['o-1'], quantity: 2));

    final request = draft.toRequest('loc-1');

    expect(request.toJson(), {
      'locationId': 'loc-1',
      'date': '2026-10-10',
      'time': '19:00',
      'partySize': 4,
      'occasion': 'BIRTHDAY',
      'note': 'Un gâteau',
      'contactPhone': '+22370000001',
      'items': [
        {'productId': 'p-1', 'optionIds': ['o-1'], 'quantity': 2},
      ],
    });
  });

  test('leaves the note out when it is blank', () {
    final request = _readyDraft().toRequest('loc-1');

    expect(request.toJson().containsKey('note'), isFalse);
  });

  test('refuses to build a request that is not ready', () {
    expect(() => BookingDraft(contactPhone: '').toRequest('loc-1'), throwsStateError);
  });

  test('can be cleared for a new request while keeping the phone', () {
    final draft = _readyDraft()
      ..note = 'x'
      ..addDish(_dish());

    draft.reset();

    expect(draft.date, isNull);
    expect(draft.slot, isNull);
    expect(draft.note, '');
    expect(draft.dishes, isEmpty);
    expect(draft.contactPhone, '70000001');
  });

  test('turns a chosen dish selection into a draft dish with its option names and price', () {
    const money = MoneyDto(amountMinorUnits: 2000, currency: 'XOF');
    final product = MenuProductDto(
      id: 'p-9',
      name: 'Burger',
      price: money,
      images: const [],
      optionGroups: [
        OptionGroupDto(
          id: 'g-1',
          name: 'Size',
          required: true,
          minSelections: 1,
          maxSelections: 1,
          options: [
            const OptionDto(id: 'o-1', name: 'Regular', priceDelta: MoneyDto(amountMinorUnits: 0, currency: 'XOF')),
            const OptionDto(id: 'o-2', name: 'Large', priceDelta: MoneyDto(amountMinorUnits: 500, currency: 'XOF')),
          ],
        ),
      ],
    );
    final selection = ItemSelection(product)
      ..toggle(product.optionGroups.single, 'o-2')
      ..incrementQuantity();

    final dish = DraftDish.fromSelection(selection);

    expect(dish.productId, 'p-9');
    expect(dish.productName, 'Burger');
    expect(dish.optionIds, ['o-2']);
    expect(dish.optionNames, ['Large']);
    expect(dish.quantity, 2);
    expect(dish.unitPrice.amountMinorUnits, 2500);
    expect(dish.lineTotal.amountMinorUnits, 5000);
  });
}
