import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/weekday_name.dart';
import '../../data/customer_counts.dart';
import '../../data/hour_orders.dart';
import '../../data/ranked_sales.dart';
import '../../data/sales_report.dart';
import '../providers/report_providers.dart';
import '../widgets/daily_sales_card.dart';
import '../widgets/headline_amount.dart';
import '../widgets/ranked_sales_card.dart';
import '../widgets/report_view.dart';
import '../widgets/sales_change.dart';

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  String _busiest(BuildContext context, AppLocalizations l10n, HourOrders busiest) {
    String clock(int hour) => '${'${hour % Duration.hoursPerDay}'.padLeft(2, '0')}:00';
    final day = toBeginningOfSentenceCase(weekdayName(context, busiest.weekday), l10n.localeName);
    return l10n.busiestHourValue(day, clock(busiest.hour), clock(busiest.hour + 1));
  }

  List<Widget> _sections(BuildContext context, SalesReport report, CustomerCounts customers) {
    final l10n = AppLocalizations.of(context);
    final current = report.current;
    return [
      AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeadlineAmount(label: l10n.salesTitle, amount: current.sales),
            SalesChange(current: current.sales, previous: report.previous.sales),
            const SizedBox(height: AmansiSpacing.s),
            AmansiFactRow(label: l10n.ordersFact, value: '${current.orders}'),
            if (current.orders > 0)
              AmansiFactRow(label: l10n.averageOrderFact, value: current.averageOrder.format(l10n.localeName)),
            if (report.busiestHour case final busiest?)
              AmansiFactRow(label: l10n.busiestHourFact, value: _busiest(context, l10n, busiest)),
          ],
        ),
      ),
      if (current.orders == 0)
        AmansiEmptyState(icon: AmansiIcons.chart, title: l10n.noSalesTitle, message: l10n.noSalesMessage)
      else
        DailySalesCard(days: report.daily),
      if (current.orders > 0) ...[
        RankedSalesCard(
          title: l10n.salesByChannelTitle,
          entries: [
            RankedSales.channel(l10n.deliveryChannel, report.delivery),
            RankedSales.channel(l10n.tableChannel, report.table),
          ],
          countLabel: l10n.ordersCount,
        ),
        AmansiSectionCard(
          title: l10n.customersTitle,
          child: AmansiFactTiles(
            facts: [
              AmansiFact(label: l10n.newCustomersLabel, value: '${customers.firstTime}'),
              AmansiFact(label: l10n.returningCustomersLabel, value: '${customers.returning}'),
            ],
          ),
        ),
      ],
      if (report.dishes.isNotEmpty)
        RankedSalesCard(title: l10n.bestDishesTitle, entries: report.dishes, countLabel: l10n.soldCount),
      if (report.locations.length > 1)
        RankedSalesCard(title: l10n.byLocationTitle, entries: report.locations, countLabel: l10n.ordersCount),
      MutedNote(l10n.salesNote),
    ];
  }

  @override
  Widget build(BuildContext context) => ReportView(
    title: AppLocalizations.of(context).salesTitle,
    reports: salesReportProviders,
    sections: (report) => _sections(context, report.sales, report.customers),
  );
}
