import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/attendance_action.dart';
import '../attendance_words.dart';

class AttendanceActions extends StatelessWidget {
  const AttendanceActions({super.key, required this.actions, required this.busy, required this.onRecord});

  final List<AttendanceAction> actions;
  final bool busy;
  final ValueChanged<AttendanceAction> onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final main = actions.where((action) => action != AttendanceAction.clear).firstOrNull;
    VoidCallback? press(AttendanceAction action) => busy ? null : () => onRecord(action);
    return Row(
      spacing: AmansiSpacing.s,
      children: [
        for (final action in actions)
          if (action != main)
            Expanded(
              child: ActionButton.secondary(label: action.label(l10n), onPressed: press(action)),
            ),
        if (main != null)
          Expanded(
            flex: 2,
            child: ActionButton(label: main.label(l10n), onPressed: press(main)),
          ),
      ],
    );
  }
}
