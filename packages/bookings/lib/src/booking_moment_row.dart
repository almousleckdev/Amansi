import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'booking_date_badge.dart';
import 'strings/booking_strings.dart';

class BookingMomentRow extends StatelessWidget {
  const BookingMomentRow({super.key, required this.startsAt, required this.details, this.trailing});

  final DateTime startsAt;
  final List<String> details;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).languageCode;
    final when = operatingTime(startsAt);
    final trailing = this.trailing;
    return Row(
      children: [
        BookingDateBadge(month: DateFormat.MMM(localeName).format(when).toUpperCase(), day: '${when.day}'),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                BookingStrings.of(context).moment(startsAt),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AmansiColors.textPrimary),
              ),
              for (final detail in details)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: AmansiSpacing.s), AmansiRowTrailing(child: trailing)],
      ],
    );
  }
}
