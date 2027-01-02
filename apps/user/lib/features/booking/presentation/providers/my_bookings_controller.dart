import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';

import '../../../../core/providers/network_providers.dart';

class MyBookingsController extends PagedListController<BookingDto> {
  @override
  Future<ApiPage<BookingDto>> loadPage(int page) => ref.read(bookingRepositoryProvider).page(page: page);

  @override
  Object idOf(BookingDto item) => item.id;
}
