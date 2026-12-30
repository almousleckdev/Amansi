import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/day_sales.dart';

class DailySalesCard extends StatefulWidget {
  const DailySalesCard({super.key, required this.days});

  final List<DaySales> days;

  @override
  State<DailySalesCard> createState() => _DailySalesCardState();
}

class _DailySalesCardState extends State<DailySalesCard> {
  static const _dateStyle = TextStyle(fontSize: 12, color: AmansiColors.textMuted);

  int? _selected;

  String _describe(AppLocalizations l10n, DaySales day) => l10n.daySalesLine(
    DateFormat.MMMEd(l10n.localeName).format(day.date),
    day.sales.format(l10n.localeName),
    l10n.ordersCount(day.orders),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = widget.days;
    final selected = switch (_selected) {
      final index? when index < days.length => index,
      _ => null,
    };
    String edge(DaySales day) => DateFormat.MMMd(l10n.localeName).format(day.date);
    return AmansiSectionCard(
      title: l10n.salesByDayTitle,
      subtitle: selected == null ? l10n.touchABarHint : _describe(l10n, days[selected]),
      child: Column(
        children: [
          AmansiBarChart(
            values: [for (final day in days) day.sales.amountMinorUnits],
            selectedIndex: selected,
            semanticLabel: l10n.salesByDayTitle,
            onSelected: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(edge(days.first), style: _dateStyle),
              Text(edge(days.last), style: _dateStyle),
            ],
          ),
        ],
      ),
    );
  }
}
