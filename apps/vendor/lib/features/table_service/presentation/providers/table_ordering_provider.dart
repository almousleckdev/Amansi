import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final tableOrderingProvider = FutureProvider.autoDispose.family<bool, String>(
  (ref, locationId) => ref.watch(tableServiceRepositoryProvider).takesOrders(locationId),
);
