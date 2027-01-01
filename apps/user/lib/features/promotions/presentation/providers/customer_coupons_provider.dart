import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/customer_coupon_dto.dart';

final customerCouponsProvider = FutureProvider.autoDispose<List<CustomerCouponDto>>(
  (ref) => ref.watch(promotionsRepositoryProvider).myCoupons(),
);
