import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/duration_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/day_summary_dto.dart';
import 'stat_tile.dart';

class TodayStats extends StatelessWidget {
  const TodayStats({super.key, required this.summary});

  final DaySummaryDto summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final online = HoursAndMinutes.of(summary.online);
    return Row(
      children: [
        Expanded(
          child: StatTile(label: l10n.deliveriesStat, value: '${summary.deliveries}'),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: StatTile(label: l10n.earningsStat, value: summary.earning.formatWithCode(localeName)),
        ),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: StatTile(label: l10n.hoursOnlineStat, value: l10n.onlineDuration(online.hours, online.paddedMinutes)),
        ),
      ],
    );
  }
}
