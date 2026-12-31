import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/agenda_day_provider.dart';
import '../providers/agenda_provider.dart';
import '../providers/operating_today_provider.dart';

class AgendaDayStrip extends ConsumerWidget {
  const AgendaDayStrip({super.key});

  static const _daysAhead = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeName = Localizations.localeOf(context).languageCode;
    final today = ref.watch(operatingTodayProvider);
    final booked = ref.watch(agendaProvider).valueOrNull?.bookedDays ?? const <DateTime>{};
    final days = [for (var ahead = 0; ahead <= _daysAhead; ahead++) today.add(Duration(days: ahead))];
    return AmansiDayStrip(
      entries: [
        for (final day in days)
          AmansiDayStripEntry(
            weekday: toBeginningOfSentenceCase(DateFormat.E(localeName).format(day), localeName),
            day: '${day.day}',
            semanticLabel: DateFormat.MMMMEEEEd(localeName).format(day),
            marked: booked.contains(day),
          ),
      ],
      selectedIndex: days.indexOf(ref.watch(agendaDayProvider)),
      onSelected: (index) => ref.read(agendaDayProvider.notifier).state = days[index],
    );
  }
}
