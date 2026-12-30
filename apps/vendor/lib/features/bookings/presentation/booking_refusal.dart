import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_repository.dart';

enum BookingRefusal {
  decline,
  cancel;

  static const maxReasonLength = 200;

  String title(AppLocalizations l10n) => switch (this) {
    decline => l10n.declineBookingTitle,
    cancel => l10n.cancelBookingTitle,
  };

  String submitLabel(AppLocalizations l10n) => switch (this) {
    decline => l10n.declineBookingAction,
    cancel => l10n.cancelBookingAction,
  };

  String doneMessage(AppLocalizations l10n) => switch (this) {
    decline => l10n.bookingDeclinedMessage,
    cancel => l10n.bookingCancelledMessage,
  };

  Future<void> send(BookingRepository bookings, String bookingId, String reason) => switch (this) {
    decline => bookings.decline(bookingId, reason),
    cancel => bookings.cancel(bookingId, reason),
  };
}
