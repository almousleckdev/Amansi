import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'waiting_bookings_controller.dart';

final waitingBookingsProvider = AsyncNotifierProvider.autoDispose<WaitingBookingsController, int>(
  WaitingBookingsController.new,
);
