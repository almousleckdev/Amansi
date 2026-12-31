import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';

class MomentField extends StatelessWidget {
  const MomentField({super.key, required this.label, required this.moment, required this.onChanged, this.error});

  static const _reach = Duration(days: 730);

  final String label;
  final DateTime moment;
  final ValueChanged<DateTime> onChanged;
  final String? error;

  Future<void> _chooseDay(BuildContext context) async {
    final day = await showAmansiDatePicker(
      context: context,
      initialDate: moment,
      firstDate: moment.subtract(_reach),
      lastDate: moment.add(_reach),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (day != null) onChanged(DateTime(day.year, day.month, day.day, moment.hour, moment.minute));
  }

  Future<void> _chooseTime(BuildContext context) async {
    final time = await showAmansiTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(moment),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (time != null) onChanged(DateTime(moment.year, moment.month, moment.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final localeName = AppLocalizations.of(context).localeName;
    return ApplicationLabel(
      label: label,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AmansiSpacing.s,
        children: [
          Expanded(
            flex: 3,
            child: ApplicationChoiceField(
              hint: label,
              value: DateFormat.yMMMd(localeName).format(moment),
              error: error,
              onTap: () => _chooseDay(context),
            ),
          ),
          Expanded(
            flex: 2,
            child: ApplicationChoiceField(
              hint: label,
              value: clockLabel(moment, localeName),
              onTap: () => _chooseTime(context),
            ),
          ),
        ],
      ),
    );
  }
}
