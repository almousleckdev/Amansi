import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'booking_reminders_notifier.dart';

final bookingRemindersProvider = AsyncNotifierProvider.autoDispose<BookingRemindersNotifier, bool>(
  BookingRemindersNotifier.new,
);
