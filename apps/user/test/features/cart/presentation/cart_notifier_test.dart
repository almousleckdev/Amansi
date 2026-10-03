import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/cart/presentation/providers/cart_provider.dart';

import '../support/fakes.dart';

void main() {
  late FakeCartRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeCartRepository();
    container = ProviderContainer(
      overrides: [cartRepositoryProvider.overrideWithValue(repository)],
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

    await container.read(cartProvider.notifier).addItem(
          locationId: 'loc-1',
          productId: 'p-1',
          optionIds: const ['o-1'],
          quantity: 3,
        );

    expect(container.read(cartProvider).requireValue.itemCount, 3);
    expect(repository.addCalls.single.optionIds, ['o-1']);
  });

  test('a failed add rethrows and keeps the previous cart', () async {
    repository.cart = buildCart(lines: [buildLine()]);
    await container.read(cartProvider.future);
    repository.addError = Exception('boom');

    await expectLater(
      container.read(cartProvider.notifier).addItem(
            locationId: 'loc-1',
            productId: 'p-1',
            optionIds: const [],
            quantity: 1,
          ),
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
}
