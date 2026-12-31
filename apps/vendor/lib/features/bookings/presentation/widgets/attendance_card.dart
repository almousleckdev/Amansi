import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/attendance_action.dart';
import '../../data/vendor_booking.dart';
import '../attendance_words.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.entry, required this.busy, required this.onRecord});

  final VendorBooking entry;
  final bool busy;
  final ValueChanged<AttendanceAction>? onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final record = onRecord;
    final actions = record == null ? const <AttendanceAction>[] : entry.attendanceActions;
    void Function()? press(AttendanceAction action) => busy ? null : () => record!(action);
    return AmansiSectionCard(
      title: l10n.attendanceTitle,
      trailing: AmansiStatusPill(label: entry.attendanceLabel(l10n), tone: entry.attendanceTone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (actions.isEmpty)
            Text(
              entry.attendance == null ? l10n.attendanceLater : l10n.attendanceClosed,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(height: AmansiSpacing.s),
            if (index == 0 && action != AttendanceAction.clear)
              ActionButton(label: action.label(l10n), onPressed: press(action))
            else
              ActionButton.secondary(label: action.label(l10n), onPressed: press(action)),
          ],
        ],
      ),
    );
  }
}
