import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/customer_loyalty_dto.dart';

final customerLoyaltyProvider = FutureProvider.autoDispose<CustomerLoyaltyDto>(
  (ref) => ref.watch(loyaltyRepositoryProvider).mine(),
);
