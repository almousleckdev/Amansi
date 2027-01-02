import 'dart:math';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../data/ranked_sales.dart';

class RankedSalesCard extends StatelessWidget {
  const RankedSalesCard({super.key, required this.title, required this.entries, required this.countLabel});

  final String title;
  final List<RankedSales> entries;
  final String Function(int count) countLabel;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final highest = entries.map((entry) => entry.sales.amountMinorUnits).fold(1, max);
    return AmansiSectionCard(
      title: title,
      child: Column(
        spacing: AmansiSpacing.m,
        children: [
          for (final entry in entries)
            AmansiLabelledBar(
              label: entry.name,
              value: entry.sales.format(locale),
              fraction: entry.sales.amountMinorUnits / highest,
              detail: countLabel(entry.count),
            ),
        ],
      ),
    );
  }
}
