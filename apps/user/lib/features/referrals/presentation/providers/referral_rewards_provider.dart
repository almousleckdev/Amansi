import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/referral_reward_dto.dart';

final referralRewardsProvider = FutureProvider.autoDispose<List<ReferralRewardDto>>((ref) {
  return ref.watch(referralRepositoryProvider).rewards();
});
