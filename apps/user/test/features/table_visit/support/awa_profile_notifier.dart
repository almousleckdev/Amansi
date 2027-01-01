import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/presentation/providers/customer_profile_provider.dart';

class AwaProfileNotifier extends CustomerProfileNotifier {
  @override
  Future<CustomerProfileDto> build() async => const CustomerProfileDto(id: '', name: 'Awa Traoré');
}
