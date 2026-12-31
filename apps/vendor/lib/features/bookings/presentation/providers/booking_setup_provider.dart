import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/booking_setup.dart';

final bookingSetupProvider = FutureProvider.autoDispose.family<BookingSetup, String>(
  (ref, locationId) => ref.watch(bookingSetupRepositoryProvider).setupOf(locationId),
);
