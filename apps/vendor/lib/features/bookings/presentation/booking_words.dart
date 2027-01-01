import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/booking_readiness.dart';
import '../data/booking_settings.dart';

final _exampleArrival = DateTime.utc(2027, 1, 3, 19);

String visitLength(AppLocalizations l10n, int minutes) =>
    minutes % 60 == 0 ? l10n.hoursLong(minutes ~/ 60) : l10n.hoursAndHalfLong(minutes ~/ 60);

extension BookingSettingsWords on BookingSettings {
  String summary(AppLocalizations l10n) => l10n.bookingRulesSummary(
    visitLength(l10n, visitMinutes),
    l10n.hoursBefore(minNoticeHours),
    l10n.guestsAtMost(largestParty),
  );

  String visitExample(AppLocalizations l10n) =>
      l10n.visitExample(formatOperatingTime(_exampleArrival.add(Duration(minutes: visitMinutes))));

  String noticeExample(AppLocalizations l10n) {
    final latest = _exampleArrival.subtract(Duration(hours: minNoticeHours));
    return l10n.noticeExample(formatOperatingTime(latest), _exampleArrival.day - latest.day);
  }
}

extension BookingReadinessWords on BookingReadiness {
  String reason(AppLocalizations l10n) => switch (this) {
    BookingReadiness.open => l10n.bookingButtonVisible,
    BookingReadiness.noHours => l10n.noHoursNoBookings,
    BookingReadiness.noTables => l10n.noTablesNoBookings,
    BookingReadiness.switchedOff => l10n.bookingsSwitchedOff,
  };
}
