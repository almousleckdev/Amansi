import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/agenda_provider.dart';
import 'providers/booking_list_providers.dart';
import 'providers/open_parties_provider.dart';
import 'providers/vendor_party_provider.dart';
import 'providers/waiting_bookings_provider.dart';

Future<void> refreshBookings(WidgetRef ref) {
  ref
    ..invalidate(openPartiesProvider)
    ..invalidate(vendorPartyProvider);
  return Future.wait([
    for (final list in bookingListProviders.values)
      if (ref.exists(list)) ref.read(list.notifier).refreshQuietly(),
    if (ref.exists(agendaProvider)) ref.read(agendaProvider.notifier).refreshQuietly(),
    if (ref.exists(waitingBookingsProvider)) ref.read(waitingBookingsProvider.notifier).refreshQuietly(),
  ]);
}
