import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/cart/presentation/providers/cart_provider.dart';

import '../support/fakes.dart';

void main() {
  late FakeCartRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeCartRepository();
    container = ProviderContainer(
      overrides: [isSignedInProvider.overrideWithValue(true), cartRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
  });

  test('loads the current cart', () async {
    repository.cart = buildCart(lines: [buildLine(quantity: 2)]);

    final cart = await container.read(cartProvider.future);

    expect(cart.itemCount, 2);
  });

  test('adding an item replaces the state with the cart the backend returns', () async {
    await container.read(cartProvider.future);

    await container
        .read(cartProvider.notifier)
        .addItem(locationId: 'loc-1', productId: 'p-1', optionIds: const ['o-1'], quantity: 3);

    expect(container.read(cartProvider).requireValue.itemCount, 3);
    expect(repository.addCalls.single.optionIds, ['o-1']);
  });

  test('a failed add rethrows and keeps the previous cart', () async {
    repository.cart = buildCart(lines: [buildLine()]);
    await container.read(cartProvider.future);
    repository.addError = Exception('boom');

    await expectLater(
      container
          .read(cartProvider.notifier)
          .addItem(locationId: 'loc-1', productId: 'p-1', optionIds: const [], quantity: 1),
      throwsException,
    );

    expect(container.read(cartProvider).requireValue.itemCount, 1);
  });

  test('clearing empties the cart', () async {
    repository.cart = buildCart(lines: [buildLine()]);
    await container.read(cartProvider.future);

    await container.read(cartProvider.notifier).clear();

    expect(container.read(cartProvider).requireValue.isEmpty, isTrue);
    expect(repository.clearCalls, 1);
  });

  test('changing a quantity replaces the state with the cart the backend returns', () async {
    repository.cart = buildCart(
      lines: [
        buildLine(id: 'l1'),
        buildLine(id: 'l2'),
      ],
    );
    await container.read(cartProvider.future);

    await container.read(cartProvider.notifier).changeQuantity('l1', 4);

    expect(repository.quantityChanges, {'l1': 4});
    expect(container.read(cartProvider).requireValue.itemCount, 5);
  });

  test('removing a line leaves the others', () async {
    repository.cart = buildCart(
      lines: [
        buildLine(id: 'l1'),
        buildLine(id: 'l2'),
      ],
    );
    await container.read(cartProvider.future);

    await container.read(cartProvider.notifier).removeLine('l1');

    expect(repository.removedLines, ['l1']);
    expect(container.read(cartProvider).requireValue.lines.map((line) => line.id), ['l2']);
  });

  test('a failed change rethrows and keeps the previous cart', () async {
    repository.cart = buildCart(lines: [buildLine(id: 'l1')]);
    await container.read(cartProvider.future);
    repository.changeError = Exception('boom');

    await expectLater(container.read(cartProvider.notifier).changeQuantity('l1', 2), throwsException);

    expect(container.read(cartProvider).requireValue.itemCount, 1);
  });
}
