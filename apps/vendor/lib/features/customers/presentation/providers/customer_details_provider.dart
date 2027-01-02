import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/customer_details.dart';

final customerDetailsProvider = FutureProvider.autoDispose.family<CustomerDetails, String>(
  (ref, customerId) => ref.watch(customerRepositoryProvider).details(customerId),
);
