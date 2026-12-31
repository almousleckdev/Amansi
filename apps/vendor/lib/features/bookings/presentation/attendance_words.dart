import 'package:amansi_design_system/amansi_design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/attendance.dart';
import '../data/attendance_action.dart';
import '../data/vendor_booking.dart';

extension AttendanceWords on VendorBooking {
  String attendanceLabel(AppLocalizations l10n) => switch (attendance) {
    null => booking.confirmedByCustomer ? l10n.guestConfirmed : l10n.guestExpected,
    Attendance.arrived => leftAt == null ? l10n.guestArrived : l10n.guestLeft,
    Attendance.noShow => l10n.guestDidNotCome,
  };

  AmansiStatusTone get attendanceTone => switch (attendance) {
    null => booking.confirmedByCustomer ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
    Attendance.arrived => leftAt == null ? AmansiStatusTone.positive : AmansiStatusTone.neutral,
    Attendance.noShow => AmansiStatusTone.negative,
  };
}

extension AttendanceActionWords on AttendanceAction {
  String label(AppLocalizations l10n) => switch (this) {
    AttendanceAction.arrived => l10n.guestArrivedAction,
    AttendanceAction.noShow => l10n.guestDidNotComeAction,
    AttendanceAction.left => l10n.freeTableAction,
    AttendanceAction.clear => l10n.correctAttendanceAction,
  };
}
