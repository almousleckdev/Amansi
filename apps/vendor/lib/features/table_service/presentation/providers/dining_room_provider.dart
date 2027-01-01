import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../bookings/presentation/providers/booking_setup_provider.dart';
import '../../data/dining_room.dart';
import 'table_ordering_provider.dart';

final diningRoomProvider = FutureProvider.autoDispose.family<DiningRoom, String>((ref, locationId) async {
  final tables = ref.watch(tableServiceRepositoryProvider);
  final setup = await ref.watch(bookingSetupProvider(locationId).future);
  final takesOrders = await ref.watch(tableOrderingProvider(locationId).future);
  return DiningRoom(takesOrders: takesOrders, tables: setup.inUse, visits: await tables.openVisits(locationId));
});
