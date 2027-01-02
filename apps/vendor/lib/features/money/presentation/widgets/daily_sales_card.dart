import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/bar_chart_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/day_sales.dart';

class DailySalesCard extends StatelessWidget {
  const DailySalesCard({super.key, required this.days});

  final List<DaySales> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String edge(DaySales day) => DateFormat.MMMd(l10n.localeName).format(day.date);
    return BarChartCard(
      title: l10n.salesByDayTitle,
      values: [for (final day in days) day.sales.amountMinorUnits],
      describe: (index) => l10n.daySalesLine(
        DateFormat.MMMEd(l10n.localeName).format(days[index].date),
        days[index].sales.format(l10n.localeName),
        l10n.ordersCount(days[index].orders),
      ),
      firstLabel: edge(days.first),
      lastLabel: edge(days.last),
    );
  }
}
