import 'package:amansi_bookings/amansi_bookings.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/booking_view.dart';

class BookingListController extends PagedListController<BookingDto> {
  BookingListController(this._view);

  final BookingView _view;

  @override
  Future<ApiPage<BookingDto>> loadPage(int page) =>
      ref.read(bookingRepositoryProvider).list(_view, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(BookingDto item) => item.id;
}
