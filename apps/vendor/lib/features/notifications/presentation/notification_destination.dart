import 'package:flutter/widgets.dart';

import '../../account/data/vendor_account.dart';
import '../../account/data/vendor_permission.dart';
import '../../bookings/presentation/booking_tab.dart';
import '../../bookings/presentation/screens/bookings_screen.dart';
import '../../money/presentation/screens/subscription_screen.dart';
import '../../reviews/presentation/screens/reviews_screen.dart';
import '../data/notification_type.dart';

Widget? notificationDestination(NotificationType? type, VendorAccount? account) {
  if (account == null) return null;
  if (type != null && type.isAboutTheSubscription && account.can(VendorPermission.financeRead)) {
    return const SubscriptionScreen();
  }
  final canReadBookings = account.can(VendorPermission.bookingRead);
  return switch (type) {
    NotificationType.bookingRequested ||
    NotificationType.bookingChanged ||
    NotificationType.bookingConfirmed ||
    NotificationType.bookingDaySummary ||
    NotificationType.bookingInOneHour ||
    NotificationType.bookingAttendanceDue ||
    NotificationType.bookingStillWaiting when canReadBookings => const BookingsScreen(),
    NotificationType.bookingCancelled when canReadBookings => const BookingsScreen(initialTab: BookingTab.history),
    NotificationType.reviewReceived when account.can(VendorPermission.reviewRead) => const ReviewsScreen(),
    _ => null,
  };
}
