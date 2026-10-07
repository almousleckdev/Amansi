import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/day_hours_dto.dart';

class OpeningHoursCard extends StatelessWidget {
  const OpeningHoursCard({super.key, required this.hours, required this.todayWeekday});

  final List<DayHoursDto> hours;
  final int todayWeekday;

  DayHoursDto? _hoursOf(int weekday) {
    for (final day in hours) {
      if (day.weekday == weekday) return day;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return AmansiSectionCard(
      title: l10n.infoOpeningHoursTitle,
      child: Column(
        children: [
          for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) ...[
            if (weekday != DateTime.monday) const AmansiDivider(),
            _DayRow(
              dayName: toBeginningOfSentenceCase(
                DateFormat.EEEE(localeName).format(DateTime(2024, 1, weekday)),
                localeName,
              )!,
              hours: _hoursOf(weekday),
              isToday: weekday == todayWeekday,
              todayLabel: l10n.infoTodayLabel,
              closedLabel: l10n.infoClosedDayLabel,
            ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.dayName,
    required this.hours,
    required this.isToday,
    required this.todayLabel,
    required this.closedLabel,
  });

  final String dayName;
  final DayHoursDto? hours;
  final bool isToday;
  final String todayLabel;
  final String closedLabel;

  @override
  Widget build(BuildContext context) {
    final emphasis = isToday ? FontWeight.w600 : FontWeight.w400;
    final color = isToday ? AmansiColors.primary : AmansiColors.textPrimary;
    final day = hours;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        children: [
          Text(
            dayName,
            style: TextStyle(fontWeight: emphasis, color: color),
          ),
          if (isToday) ...[
            const SizedBox(width: AmansiSpacing.s),
            AmansiStatusPill(label: todayLabel, tone: AmansiStatusTone.neutral),
          ],
          const Spacer(),
          Text(
            day == null ? closedLabel : '${day.opensAt} – ${day.closesAt}',
            style: TextStyle(fontWeight: emphasis, color: day == null ? AmansiColors.textMuted : color),
          ),
        ],
      ),
    );
  }
}
