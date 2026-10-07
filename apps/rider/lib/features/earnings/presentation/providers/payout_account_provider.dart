import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/payout_account_dto.dart';

final payoutAccountProvider = FutureProvider.autoDispose<PayoutAccountDto?>(
  (ref) => ref.watch(earningsRepositoryProvider).payoutAccount(),
);
