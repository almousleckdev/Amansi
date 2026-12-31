import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ClosedDaysCard extends StatelessWidget {
  const ClosedDaysCard({super.key, required this.days, required this.today, required this.onChanged});

  static const _daysAhead = 365;

  final List<DateTime> days;
  final DateTime today;
  final ValueChanged<List<DateTime>> onChanged;

  Future<void> _add(BuildContext context) async {
    final first = DateTime(today.year, today.month, today.day);
    final picked = await showAmansiDatePicker(
      context: context,
      initialDate: first,
      firstDate: first,
      lastDate: DateTime(first.year, first.month, first.day + _daysAhead),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (picked == null || days.any((day) => DateUtils.isSameDay(day, picked))) return;
    onChanged([...days, DateUtils.dateOnly(picked)]..sort());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      title: l10n.closedDaysTitle,
      subtitle: l10n.closedDaysHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final day in days)
            Row(
              children: [
                Expanded(
                  child: Text(DateFormat.yMMMMEEEEd(l10n.localeName).format(day), style: const TextStyle(fontSize: 14)),
                ),
                AmansiIconButton(
                  icon: AmansiIcons.close,
                  size: 20,
                  tooltip: l10n.removeClosedDayAction,
                  onPressed: () => onChanged([
                    for (final known in days)
                      if (known != day) known,
                  ]),
                ),
              ],
            ),
          AmansiTextButton(fontSize: 14, label: l10n.addClosedDayAction, onPressed: () => _add(context)),
        ],
      ),
    );
  }
}
