import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/opening_day.dart';

class OpeningDayRow extends StatelessWidget {
  const OpeningDayRow({super.key, required this.day, required this.onChanged});

  final OpeningDay day;
  final ValueChanged<OpeningDay> onChanged;

  String _name(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final name = DateFormat.EEEE(locale).format(DateTime(2024, 1, day.weekday));
    return toBeginningOfSentenceCase(name, locale);
  }

  Future<void> _pick(BuildContext context, int minutes, OpeningDay Function(int minutes) changed) async {
    final picked = await showAmansiTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      doneLabel: AppLocalizations.of(context).doneAction,
    );
    if (picked != null && context.mounted) onChanged(changed(picked.hour * 60 + picked.minute));
  }

  Widget _time(BuildContext context, int minutes, OpeningDay Function(int minutes) changed) => AmansiTextButton(
    fontSize: 14,
    label: OpeningDay.clockLabel(minutes),
    onPressed: () => _pick(context, minutes, changed),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = !day.isOpen
        ? null
        : !day.hasValidHours
        ? l10n.sameTimeMessage
        : day.closesNextDay
        ? l10n.closesNextDayMessage
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(_name(context), style: const TextStyle(fontSize: 14))),
            if (day.isOpen) ...[
              _time(context, day.opensAt, (minutes) => day.copyWith(opensAt: minutes)),
              const Text('–'),
              _time(context, day.closesAt, (minutes) => day.copyWith(closesAt: minutes)),
            ] else
              Text(l10n.closedDayLabel, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
            const SizedBox(width: AmansiSpacing.s),
            Semantics(
              label: _name(context),
              child: AmansiSwitch(
                value: day.isOpen,
                onChanged: (open) => onChanged(day.copyWith(isOpen: open)),
              ),
            ),
          ],
        ),
        if (note != null)
          Text(
            note,
            style: TextStyle(fontSize: 12, color: day.hasValidHours ? AmansiColors.textMuted : AmansiColors.danger),
          ),
      ],
    );
  }
}
