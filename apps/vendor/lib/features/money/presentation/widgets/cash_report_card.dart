import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/widgets/muted_note.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/cash_report.dart';
import 'headline_amount.dart';

class CashReportCard extends StatelessWidget {
  const CashReportCard({super.key, required this.report});

  final CashReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeadlineAmount(label: l10n.cashKeptLabel, amount: report.kept),
          const SizedBox(height: AmansiSpacing.s),
          if (report.reversed.amountMinorUnits > 0)
            AmansiFactRow(label: l10n.cashCorrectedFact, value: report.reversed.format(locale)),
          if (report.visitsLeftUnpaid > 0)
            AmansiFactRow(label: l10n.leftUnpaidLabel, value: report.leftUnpaid.format(locale)),
          MutedNote(l10n.cashReportNote),
        ],
      ),
    );
  }
}
