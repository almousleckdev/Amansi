import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/agenda_provider.dart';
import 'providers/booking_list_providers.dart';
import 'providers/waiting_bookings_provider.dart';

Future<void> refreshBookings(WidgetRef ref) => Future.wait([
  for (final list in bookingListProviders.values)
    if (ref.exists(list)) ref.read(list.notifier).refreshQuietly(),
  if (ref.exists(agendaProvider)) ref.read(agendaProvider.notifier).refreshQuietly(),
  if (ref.exists(waitingBookingsProvider)) ref.read(waitingBookingsProvider.notifier).refreshQuietly(),
]);
