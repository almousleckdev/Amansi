import 'dart:math';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../data/ranked_sales.dart';

class RankedSalesCard extends StatelessWidget {
  const RankedSalesCard({super.key, required this.title, required this.entries, required this.countLabel});

  static const _nameStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary);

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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AmansiSpacing.xs,
              children: [
                Row(
                  spacing: AmansiSpacing.s,
                  children: [
                    Expanded(child: Text(entry.name, style: _nameStyle)),
                    AmansiRowTrailing(child: Text(entry.sales.format(locale), style: _nameStyle)),
                  ],
                ),
                AmansiDistributionBar(fraction: entry.sales.amountMinorUnits / highest),
                Text(countLabel(entry.count), style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
              ],
            ),
        ],
      ),
    );
  }
}
