import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../data/customer_profile_dto.dart';

class CustomerProfileNotifier extends AutoDisposeAsyncNotifier<CustomerProfileDto> {
  @override
  Future<CustomerProfileDto> build() async {
    if (!ref.watch(isSignedInProvider)) return const CustomerProfileDto(id: '');
    return ref.read(customerProfileRepositoryProvider).getProfile();
  }
}

final customerProfileProvider = AsyncNotifierProvider.autoDispose<CustomerProfileNotifier, CustomerProfileDto>(
  CustomerProfileNotifier.new,
);
