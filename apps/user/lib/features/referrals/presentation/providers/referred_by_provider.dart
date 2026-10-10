import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/referred_by_dto.dart';

final referredByProvider = FutureProvider.autoDispose<ReferredByDto?>((ref) {
  return ref.watch(referralRepositoryProvider).referredBy();
});
