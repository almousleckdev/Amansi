import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/address_dto.dart';
import 'address_list_provider.dart';
import 'chosen_address_provider.dart';

final selectedAddressProvider = FutureProvider.autoDispose<AddressDto?>((ref) async {
  final chosen = await ref.watch(chosenAddressProvider.future);
  if (chosen != null) return chosen;
  final addresses = await ref.watch(addressListProvider.future);
  for (final address in addresses) {
    if (address.isDefault) return address;
  }
  return addresses.firstOrNull;
});
