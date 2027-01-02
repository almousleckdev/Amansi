import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../bookings/presentation/providers/booking_setup_provider.dart';

final tableOrderingProvider = FutureProvider.autoDispose.family<bool, String>((ref, locationId) async {
  final tables = ref.watch(tableServiceRepositoryProvider);
  await ref.watch(bookingSetupProvider(locationId).future);
  return tables.takesOrders(locationId);
});
