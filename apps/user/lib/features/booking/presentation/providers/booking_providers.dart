import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import 'my_bookings_controller.dart';

typedef SlotsQuery = ({String locationId, DateTime day, int partySize, String? excludingBookingId});

final bookingSlotsProvider = FutureProvider.autoDispose.family<List<SlotDto>, SlotsQuery>((ref, query) {
  return ref
      .read(bookingRepositoryProvider)
      .fetchSlots(query.locationId, query.day, query.partySize, excludingBookingId: query.excludingBookingId);
});

final locationBookingsProvider = FutureProvider.autoDispose.family<List<BookingDto>, String>((ref, locationId) async {
  if (!ref.watch(isSignedInProvider)) return const [];
  return (await ref.read(bookingRepositoryProvider).page(locationId: locationId)).items;
});

final myBookingsProvider = AsyncNotifierProvider.autoDispose<MyBookingsController, PagedList<BookingDto>>(
  MyBookingsController.new,
);

final bookingProvider = FutureProvider.autoDispose.family<BookingDto, String>(
  (ref, bookingId) => ref.watch(bookingRepositoryProvider).find(bookingId),
);
