import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../data/booking_terms.dart';

final bookingTermsProvider = FutureProvider.autoDispose.family<BookingTerms, String>(
  (ref, locationId) => ref.watch(partyRepositoryProvider).termsOf(locationId),
);

final openPartiesProvider = FutureProvider.autoDispose<List<PartyRequest>>((ref) async {
  if (!ref.watch(isSignedInProvider)) return const [];
  return ref.watch(partyRepositoryProvider).open();
});

final partyProvider = FutureProvider.autoDispose.family<PartyRequest, String>(
  (ref, partyId) => ref.watch(partyRepositoryProvider).find(partyId),
);
