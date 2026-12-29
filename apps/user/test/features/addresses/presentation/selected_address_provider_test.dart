import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/user_auth/presentation/providers/session_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/addresses/presentation/providers/chosen_address_provider.dart';
import 'package:user_app/features/addresses/presentation/providers/selected_address_provider.dart';

import '../support/fakes.dart';

ProviderContainer _container(FakeAddressRepository repository, FakeSelectedAddressStore store) {
  final container = ProviderContainer(
    overrides: [
      isSignedInProvider.overrideWithValue(true),
      addressRepositoryProvider.overrideWithValue(repository),
      selectedAddressStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('resolves to null when the customer has no saved addresses', () async {
    final container = _container(FakeAddressRepository(), FakeSelectedAddressStore());

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected, isNull);
  });

  test('resolves to the default address when nothing is stored', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore());

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a2');
  });

  test('resolves to the stored address id when it still exists', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore()..stored = 'a1');

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a1');
  });

  test('falls back to the default when the stored address id no longer exists', () async {
    final repository = FakeAddressRepository()..addresses = [buildAddress(id: 'a2', isDefault: true)];
    final container = _container(repository, FakeSelectedAddressStore()..stored = 'deleted-address');

    final selected = await container.read(selectedAddressProvider.future);

    expect(selected?.id, 'a2');
  });

  test('choosing an address persists it and delivers there', () async {
    final repository = FakeAddressRepository()
      ..addresses = [buildAddress(id: 'a1'), buildAddress(id: 'a2', isDefault: true)];
    final store = FakeSelectedAddressStore();
    final container = _container(repository, store);
    await container.read(selectedAddressProvider.future);

    await container.read(chosenAddressProvider.notifier).choose(repository.addresses.first);

    expect(store.stored, 'a1');
    expect((await container.read(selectedAddressProvider.future))?.id, 'a1');
  });
}
