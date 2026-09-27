import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/address_dto.dart';

class AddressListNotifier extends AutoDisposeAsyncNotifier<List<AddressDto>> {
  @override
  Future<List<AddressDto>> build() {
    return ref.read(addressRepositoryProvider).list();
  }
}

final addressListProvider = AsyncNotifierProvider.autoDispose<AddressListNotifier, List<AddressDto>>(
  AddressListNotifier.new,
);
