import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_view.dart';

extension BookingViewWords on BookingView {
  String label(AppLocalizations l10n) => switch (this) {
    BookingView.requests => l10n.bookingRequestsTab,
    BookingView.upcoming => l10n.upcomingBookingsTab,
    BookingView.history => l10n.historyTitle,
  };

  String emptyTitle(AppLocalizations l10n) => switch (this) {
    BookingView.requests => l10n.noBookingRequestsTitle,
    BookingView.upcoming => l10n.noUpcomingBookingsTitle,
    BookingView.history => l10n.noPastBookingsTitle,
  };

  String emptyMessage(AppLocalizations l10n) => switch (this) {
    BookingView.requests => l10n.noBookingRequestsMessage,
    BookingView.upcoming => l10n.noUpcomingBookingsMessage,
    BookingView.history => l10n.noPastBookingsMessage,
  };
}
