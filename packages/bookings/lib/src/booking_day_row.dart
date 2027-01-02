import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'pick_booking_day.dart';
import 'strings/booking_strings.dart';

class BookingDayRow extends StatelessWidget {
  const BookingDayRow({super.key, required this.today, required this.selected, required this.onChosen, this.last});

  final DateTime today;
  final DateTime selected;
  final DateTime? last;
  final ValueChanged<DateTime> onChosen;

  Future<void> _choose(BuildContext context) async {
    final day = await pickBookingDay(context, today: today, selected: selected, last: last);
    if (day != null && context.mounted) onChosen(day);
  }

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return AmansiDetailRow(
      icon: AmansiIcons.calendar,
      label: strings.dayLabel,
      value: strings.wholeDay(selected),
      trailing: const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.textMuted),
      onTap: () => _choose(context),
    );
  }
}
