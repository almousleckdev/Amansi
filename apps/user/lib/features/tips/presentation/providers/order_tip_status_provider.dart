import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_tip_status_dto.dart';

final orderTipStatusProvider = FutureProvider.autoDispose.family<OrderTipStatusDto, String>(
  (ref, orderId) => ref.watch(tipRepositoryProvider).statusOf(orderId),
);
