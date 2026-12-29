import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/address_dto.dart';
import '../../data/secure_selected_address_store.dart';
import '../../data/selected_address_store.dart';
import 'address_list_provider.dart';

final selectedAddressStoreProvider = Provider<SelectedAddressStore>((ref) {
  return SecureSelectedAddressStore();
});

class ChosenAddressNotifier extends AutoDisposeAsyncNotifier<AddressDto?> {
  @override
  Future<AddressDto?> build() async {
    final addresses = await ref.watch(addressListProvider.future);
    if (addresses.isEmpty) return null;
    final storedId = await ref.read(selectedAddressStoreProvider).read();
    for (final address in addresses) {
      if (address.id == storedId) return address;
    }
    return null;
  }

  Future<void> choose(AddressDto address) async {
    await ref.read(selectedAddressStoreProvider).save(address.id);
    state = AsyncData(address);
  }

  Future<void> followPhone() async {
    await ref.read(selectedAddressStoreProvider).clear();
    state = const AsyncData(null);
  }
}

final chosenAddressProvider = AsyncNotifierProvider.autoDispose<ChosenAddressNotifier, AddressDto?>(
  ChosenAddressNotifier.new,
);
