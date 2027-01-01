import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/vendor_booking.dart';

final vendorBookingProvider = FutureProvider.autoDispose.family<VendorBooking, String>(
  (ref, bookingId) => ref.watch(bookingRepositoryProvider).find(bookingId),
);
