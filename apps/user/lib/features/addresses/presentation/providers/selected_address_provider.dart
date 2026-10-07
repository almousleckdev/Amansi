import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/address_dto.dart';
import '../../data/selected_address_store.dart';
import '../../data/secure_selected_address_store.dart';
import 'address_list_provider.dart';

final selectedAddressStoreProvider = Provider<SelectedAddressStore>((ref) {
  return SecureSelectedAddressStore();
});

class SelectedAddressNotifier extends AutoDisposeAsyncNotifier<AddressDto?> {
  @override
  Future<AddressDto?> build() async {
    final addresses = await ref.watch(addressListProvider.future);
    if (addresses.isEmpty) {
      return null;
    }

    final storedId = await ref.read(selectedAddressStoreProvider).read();
    if (storedId != null) {
      for (final address in addresses) {
        if (address.id == storedId) {
          return address;
        }
      }
    }

    for (final address in addresses) {
      if (address.isDefault) {
        return address;
      }
    }
    return addresses.first;
  }

  Future<void> select(AddressDto address) async {
    await ref.read(selectedAddressStoreProvider).save(address.id);
    state = AsyncData(address);
  }
}

final selectedAddressProvider =
    AsyncNotifierProvider.autoDispose<SelectedAddressNotifier, AddressDto?>(
      SelectedAddressNotifier.new,
    );
