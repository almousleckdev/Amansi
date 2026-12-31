import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_view.dart';

enum BookingTab {
  requests,
  agenda,
  history;

  BookingView? get view => switch (this) {
    requests => BookingView.requests,
    agenda => null,
    history => BookingView.history,
  };

  String label(AppLocalizations l10n) => switch (this) {
    requests => l10n.bookingRequestsTab,
    agenda => l10n.bookingAgendaTab,
    history => l10n.historyTitle,
  };
}
