import 'package:flutter/widgets.dart';

import '../../account/data/vendor_account.dart';
import '../../account/data/vendor_permission.dart';
import '../../bookings/data/booking_view.dart';
import '../../bookings/presentation/screens/booking_list_screen.dart';
import '../../bookings/presentation/screens/bookings_screen.dart';
import '../../bookings/presentation/screens/party_request_screen.dart';
import '../../money/presentation/screens/subscription_screen.dart';
import '../../reviews/presentation/screens/reviews_screen.dart';
import '../../table_service/presentation/screens/table_visit_screen.dart';
import '../data/notification_type.dart';

Widget? notificationDestination(NotificationType? type, VendorAccount? account, {String? visitId, String? partyId}) {
  if (account == null) return null;
  if (type != null && type.isAboutTheSubscription && account.can(VendorPermission.financeRead)) {
    return const SubscriptionScreen();
  }
  if (type != null && type.isAboutATable && visitId != null && account.can(VendorPermission.orderRead)) {
    return TableVisitScreen(visitId: visitId);
  }
  final canReadBookings = account.can(VendorPermission.bookingRead);
  if (partyId != null && canReadBookings) return PartyRequestScreen(partyId: partyId);
  return switch (type) {
    NotificationType.bookingRequested ||
    NotificationType.bookingChanged ||
    NotificationType.bookingStillWaiting when canReadBookings => const BookingListScreen(view: BookingView.requests),
    NotificationType.bookingConfirmed ||
    NotificationType.bookingDaySummary ||
    NotificationType.bookingInOneHour ||
    NotificationType.bookingAttendanceDue when canReadBookings => const BookingsScreen(),
    NotificationType.bookingCancelled when canReadBookings => const BookingListScreen(view: BookingView.history),
    NotificationType.reviewReceived when account.can(VendorPermission.reviewRead) => const ReviewsScreen(),
    _ => null,
  };
}
