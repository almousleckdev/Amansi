import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/loyalty_overview.dart';

final loyaltyProvider = FutureProvider.autoDispose<LoyaltyOverview>(
  (ref) => ref.watch(loyaltyRepositoryProvider).overview(),
);
