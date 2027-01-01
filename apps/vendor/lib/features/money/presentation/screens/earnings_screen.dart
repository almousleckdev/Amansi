import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/cash_report.dart';
import '../../data/earnings_report.dart';
import '../providers/report_providers.dart';
import '../widgets/cash_report_card.dart';
import '../widgets/daily_sales_card.dart';
import '../widgets/headline_amount.dart';
import '../../../../core/widgets/muted_note.dart';
import '../widgets/ranked_sales_card.dart';
import '../widgets/report_view.dart';
import '../widgets/sales_change.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  List<Widget> _sections(AppLocalizations l10n, EarningsReport report, CashReport cash) {
    final current = report.current;
    final lifetime = report.lifetime;
    final locale = l10n.localeName;
    return [
      AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeadlineAmount(label: l10n.netEarningsLabel, amount: current.sales),
            SalesChange(current: current.sales, previous: report.previous.sales),
            const SizedBox(height: AmansiSpacing.s),
            AmansiFactRow(label: l10n.grossSalesFact, value: current.gross.format(locale)),
            AmansiFactRow(label: l10n.refundedFact, value: current.refunded.format(locale)),
            AmansiFactRow(label: l10n.keptOrdersFact, value: '${current.orders}'),
          ],
        ),
      ),
      if (!cash.isEmpty) CashReportCard(report: cash),
      if (current.orders > 0) DailySalesCard(days: report.daily),
      if (report.locations.length > 1)
        RankedSalesCard(title: l10n.byLocationTitle, entries: report.locations, countLabel: l10n.ordersCount),
      AmansiSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeadlineAmount(label: l10n.lifetimeEarningsLabel, amount: lifetime.sales),
            const SizedBox(height: AmansiSpacing.s),
            AmansiFactRow(label: l10n.paidOrdersFact, value: '${lifetime.orders + lifetime.refundedOrders}'),
            AmansiFactRow(label: l10n.refundedFact, value: lifetime.refunded.format(locale)),
          ],
        ),
      ),
      MutedNote(l10n.earningsNote),
      MutedNote(l10n.payoutsNote),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ReportView(
      title: l10n.earningsTitle,
      reports: earningsReportProviders,
      sections: (reports) => _sections(l10n, reports.earnings, reports.cash),
    );
  }
}
