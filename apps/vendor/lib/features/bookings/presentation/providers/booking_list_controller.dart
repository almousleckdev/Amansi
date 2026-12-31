import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/booking_view.dart';
import '../../data/vendor_booking.dart';

class BookingListController extends PagedListController<VendorBooking> {
  BookingListController(this._view);

  final BookingView _view;

  @override
  Future<ApiPage<VendorBooking>> loadPage(int page) =>
      ref.read(bookingRepositoryProvider).list(_view, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(VendorBooking item) => item.id;
}
