import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/earnings_period.dart';

class EarningsHeroCard extends StatelessWidget {
  const EarningsHeroCard({
    super.key,
    required this.period,
    required this.earning,
    required this.tips,
    required this.deliveries,
  });

  static const _badgeSize = 56.0;

  final EarningsPeriod period;
  final MoneyDto earning;
  final MoneyDto tips;
  final int deliveries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final title = switch (period) {
      EarningsPeriod.today => l10n.earningsToday,
      EarningsPeriod.week => l10n.earningsWeek,
      EarningsPeriod.month => l10n.earningsMonth,
    };
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                ),
                const SizedBox(height: AmansiSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    earning.formatWithCode(localeName),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                  ),
                ),
                const SizedBox(height: AmansiSpacing.xs),
                Row(
                  children: [
                    const AmansiIcon(AmansiIcons.deliveries, size: 16, color: AmansiColors.textMuted),
                    const SizedBox(width: AmansiSpacing.xs),
                    Text(l10n.deliveriesCount(deliveries), style: const TextStyle(color: AmansiColors.textMuted)),
                  ],
                ),
                if (tips.amountMinorUnits > 0) ...[
                  const SizedBox(height: AmansiSpacing.xs),
                  Row(
                    children: [
                      const AmansiIcon(AmansiIcons.favoriteFilled, size: 16, color: AmansiColors.textMuted),
                      const SizedBox(width: AmansiSpacing.xs),
                      Flexible(
                        child: Text(
                          l10n.earningsTipsLabel(tips.formatWithCode(localeName)),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AmansiColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.m),
          const AmansiIconBadge(icon: AmansiIcons.chart, size: _badgeSize),
        ],
      ),
    );
  }
}
