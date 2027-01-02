import 'package:intl/intl.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/bar_chart_card.dart';
import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../money/presentation/widgets/report_view.dart';
import '../../../restaurant/presentation/weekday_name.dart';
import '../../data/booking_figures.dart';
import '../providers/booking_figures_providers.dart';
import '../widgets/booking_outcomes_card.dart';

class BookingFiguresScreen extends StatelessWidget {
  const BookingFiguresScreen({super.key});

  List<Widget> _sections(BuildContext context, BookingFigures figures) {
    final l10n = AppLocalizations.of(context);
    if (figures.isEmpty) {
      return [
        AmansiEmptyState(
          icon: AmansiIcons.calendar,
          title: l10n.noBookingFiguresTitle,
          message: l10n.noBookingFiguresMessage,
        ),
      ];
    }
    final roomFilled = figures.roomFilledPercent;
    String day(int index) => weekdayName(context, index + 1);
    return [
      AmansiSectionCard(
        child: AmansiFactTiles(
          facts: [
            AmansiFact(label: l10n.peopleReceivedLabel, value: '${figures.people}'),
            if (roomFilled != null)
              AmansiFact(
                label: l10n.roomFilledLabel,
                value: NumberFormat.percentPattern(l10n.localeName).format(roomFilled / 100),
              ),
          ],
        ),
      ),
      BookingOutcomesCard(figures: figures),
      if (figures.people > 0)
        BarChartCard(
          title: l10n.peopleByWeekdayTitle,
          values: figures.peopleByWeekday,
          describe: (index) => l10n.weekdayPeopleLine(
            toBeginningOfSentenceCase(day(index), l10n.localeName),
            figures.peopleByWeekday[index],
          ),
          firstLabel: day(0),
          lastLabel: day(figures.peopleByWeekday.length - 1),
          initiallySelected: figures.busiestDay,
        ),
      if (roomFilled != null) MutedNote(l10n.roomFilledNote),
    ];
  }

  @override
  Widget build(BuildContext context) => ReportView(
    title: AppLocalizations.of(context).bookingsTitle,
    reports: bookingFiguresProviders,
    sections: (figures) => _sections(context, figures),
  );
}
