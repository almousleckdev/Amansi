import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/booking_setup.dart';
import 'booking_setup_controller.dart';

final bookingSetupProvider = AsyncNotifierProvider.autoDispose.family<BookingSetupController, BookingSetup, String>(
  BookingSetupController.new,
);
