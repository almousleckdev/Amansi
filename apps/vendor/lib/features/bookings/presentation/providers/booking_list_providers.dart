import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/paged_list.dart';
import '../../data/booking_view.dart';
import '../../data/vendor_booking.dart';
import 'booking_list_controller.dart';

final bookingListProviders = {
  for (final view in BookingView.values)
    view: AsyncNotifierProvider.autoDispose<BookingListController, PagedList<VendorBooking>>(
      () => BookingListController(view),
    ),
};
