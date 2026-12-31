import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';

final freeTimesProvider = FutureProvider.autoDispose
    .family<List<SlotDto>, ({String locationId, DateTime day, int guests})>(
      (ref, wanted) => ref.watch(bookingRepositoryProvider).freeTimes(wanted.locationId, wanted.day, wanted.guests),
    );
