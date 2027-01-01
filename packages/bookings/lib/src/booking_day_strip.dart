import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class BookingDayStrip extends StatelessWidget {
  const BookingDayStrip({
    super.key,
    required this.today,
    required this.selected,
    required this.onSelected,
    this.booked = const {},
  });

  static const daysAhead = 60;

  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;
  final Set<DateTime> booked;

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).languageCode;
    final days = [for (var ahead = 0; ahead <= daysAhead; ahead++) today.add(Duration(days: ahead))];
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
      selectedIndex: days.indexOf(selected),
      onSelected: (index) => onSelected(days[index]),
    );
  }
}
