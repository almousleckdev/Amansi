import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../data/address_dto.dart';

class AddressListNotifier extends AutoDisposeAsyncNotifier<List<AddressDto>> {
  @override
  Future<List<AddressDto>> build() async {
    if (!ref.watch(isSignedInProvider)) return const [];
    return ref.read(addressRepositoryProvider).list();
  }
}

final addressListProvider = AsyncNotifierProvider.autoDispose<AddressListNotifier, List<AddressDto>>(
  AddressListNotifier.new,
);
