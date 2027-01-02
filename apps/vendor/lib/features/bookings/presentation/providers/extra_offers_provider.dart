import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final extraOffersProvider = FutureProvider.autoDispose.family<List<ExtraOffer>, String>(
  (ref, locationId) => ref.watch(bookingSetupRepositoryProvider).extrasOf(locationId),
);
