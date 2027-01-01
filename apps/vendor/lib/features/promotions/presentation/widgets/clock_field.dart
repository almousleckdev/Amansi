import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/data/opening_day.dart';

class ClockField extends StatelessWidget {
  const ClockField({super.key, required this.label, required this.minutes, required this.onChanged, this.error});

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;
  final String? error;

  Future<void> _choose(BuildContext context) async {
    final time = await showAmansiTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (time != null) onChanged(time.hour * 60 + time.minute);
  }

  @override
  Widget build(BuildContext context) => ApplicationLabel(
    label: label,
    child: ApplicationChoiceField(
      hint: label,
      value: OpeningDay.clockLabel(minutes),
      error: error,
      onTap: () => _choose(context),
    ),
  );
}
