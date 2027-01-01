import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final staffCashProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(tableServiceRepositoryProvider).staffMayCollect(),
);
